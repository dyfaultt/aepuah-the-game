// Assemble the native Godot PNG / WAV capture into one shareable H.264 video.
import Foundation
import AVFoundation
import ImageIO
let dir = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
let dest = URL(fileURLWithPath: CommandLine.arguments[2])
// Dylan's test scenes include a startup frame and an empty teardown frame.
let trim=CommandLine.arguments.contains("--trim-scene") ? 1 : 0
let frames = try FileManager.default.contentsOfDirectory(atPath:dir.path).filter { $0.hasSuffix(".png") }.sorted().dropFirst(trim).dropLast(trim)
precondition(frames.count>0 && !FileManager.default.fileExists(atPath:dest.path))
let silent = dir.appendingPathComponent(UUID().uuidString+".mp4")
let video = try AVAssetWriter(outputURL:silent,fileType:.mp4)
let first=CGImageSourceCreateWithURL(dir.appendingPathComponent(frames.first!) as CFURL,nil)!
let dimensions=CGImageSourceCopyPropertiesAtIndex(first,0,nil) as! [CFString:Any]
let w=dimensions[kCGImagePropertyPixelWidth] as! Int, h=dimensions[kCGImagePropertyPixelHeight] as! Int
let input=AVAssetWriterInput(mediaType:.video,outputSettings:[
    AVVideoCodecKey:AVVideoCodecType.h264,
    AVVideoWidthKey:w,AVVideoHeightKey:h,
    AVVideoCompressionPropertiesKey:[AVVideoAverageBitRateKey:6200000,AVVideoExpectedSourceFrameRateKey:30]])
let adaptor=AVAssetWriterInputPixelBufferAdaptor(assetWriterInput:input,sourcePixelBufferAttributes:[
    kCVPixelBufferWidthKey as String:w,kCVPixelBufferHeightKey as String:h,
    kCVPixelBufferPixelFormatTypeKey as String:kCVPixelFormatType_32BGRA,
    kCVPixelBufferCGImageCompatibilityKey as String:true,
    kCVPixelBufferCGBitmapContextCompatibilityKey as String:true])
video.add(input)
precondition(video.startWriting())
video.startSession(atSourceTime:.zero)
let cs=CGColorSpace(name:CGColorSpace.sRGB)!
for (idx,file) in frames.enumerated() {
    while !input.isReadyForMoreMediaData {
        if let error=video.error {throw error}
        Thread.sleep(forTimeInterval:0.004)
    }
    autoreleasepool {
        let source=CGImageSourceCreateWithURL(dir.appendingPathComponent(file) as CFURL,nil)!
        let image=CGImageSourceCreateImageAtIndex(source,0,nil)!
        var buffer:CVPixelBuffer?
        precondition(CVPixelBufferPoolCreatePixelBuffer(nil,adaptor.pixelBufferPool!,&buffer)==kCVReturnSuccess)
        let b=buffer!
        CVPixelBufferLockBaseAddress(b,[])
        let graphics=CGContext(data:CVPixelBufferGetBaseAddress(b),width:w,height:h,bitsPerComponent:8,bytesPerRow:CVPixelBufferGetBytesPerRow(b),space:cs,bitmapInfo:CGBitmapInfo.byteOrder32Little.rawValue | CGImageAlphaInfo.premultipliedFirst.rawValue)!
        graphics.draw(image,in:CGRect(x:0,y:0,width:w,height:h))
        CVPixelBufferUnlockBaseAddress(b,[])
        precondition(adaptor.append(b,withPresentationTime:CMTime(value:Int64(idx),timescale:30)))
    }
}
input.markAsFinished()
let stop=DispatchSemaphore(value:0)
video.finishWriting { stop.signal() }
stop.wait()
if let error=video.error { throw error }
let final=AVMutableComposition()
for (type,url) in [(AVMediaType.video,silent),(AVMediaType.audio,dir.appendingPathComponent("round.wav"))] {
    let asset=AVURLAsset(url:url)
    let track=asset.tracks(withMediaType:type)[0]
    let start=CMTime(value:type == .audio ? Int64(trim) : 0,timescale:30)
    let duration=CMTimeMinimum(CMTimeSubtract(track.timeRange.duration,start),CMTime(value:Int64(frames.count),timescale:30))
    let slice=CMTimeRange(start:CMTimeAdd(track.timeRange.start,start),duration:duration)
    try final.addMutableTrack(withMediaType:type,preferredTrackID:kCMPersistentTrackID_Invalid)!.insertTimeRange(slice,of:track,at:.zero)
}
let exporter=AVAssetExportSession(asset:final,presetName:AVAssetExportPresetHighestQuality)!
exporter.outputURL=dest
exporter.outputFileType = .mp4
exporter.shouldOptimizeForNetworkUse=true
exporter.exportAsynchronously {stop.signal()}
stop.wait()
if let error=exporter.error {throw error}
let check=AVURLAsset(url:dest)
print("Frames", frames.count,"seconds",check.duration.seconds,"tracks",check.tracks.count,"size",check.tracks(withMediaType:.video)[0].naturalSize)
