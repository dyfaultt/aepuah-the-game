// Make a frame-locked split-screen reel from paired Godot captures.
// swift tools/encode-wardrobe.swift oldFrames newFrames output.mp4
import Foundation
import AVFoundation
import AppKit
import ImageIO
// With --chase as the first argument, encode full-width gameplay instead.
let chase = CommandLine.arguments[1]=="--chase"
let old = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory:true)
let new = URL(fileURLWithPath: CommandLine.arguments[2], isDirectory:true)
let dest = URL(fileURLWithPath: CommandLine.arguments[3])
let names = ["Dylan J","Iggy","Braeden","Dylan M"]
let frameCount = chase ? 240 : 432
let w=chase ? 1280 : 1440, h=792
let film = try AVAssetWriter(outputURL:dest,fileType:.mp4)
film.shouldOptimizeForNetworkUse=true
let input=AVAssetWriterInput(mediaType:.video,outputSettings:[
    AVVideoCodecKey:AVVideoCodecType.h264, AVVideoWidthKey:w,AVVideoHeightKey:h,
    AVVideoCompressionPropertiesKey:[AVVideoAverageBitRateKey:10500000,AVVideoExpectedSourceFrameRateKey:30,AVVideoMaxKeyFrameIntervalKey:30]])
let adaptor=AVAssetWriterInputPixelBufferAdaptor(assetWriterInput:input,sourcePixelBufferAttributes:[
    kCVPixelBufferWidthKey as String:w,kCVPixelBufferHeightKey as String:h,
    kCVPixelBufferPixelFormatTypeKey as String:kCVPixelFormatType_32BGRA,
    kCVPixelBufferCGImageCompatibilityKey as String:true,
    kCVPixelBufferCGBitmapContextCompatibilityKey as String:true])
film.add(input)
precondition(film.startWriting())
film.startSession(atSourceTime:.zero)
let cs=CGColorSpace(name:CGColorSpace.sRGB)!
let mint=NSColor(srgbRed:0.51,green:0.958,blue:0.78,alpha:1)
let grey=NSColor(srgbRed:0.69,green:0.76,blue:0.89,alpha:1)
func title(_ s:String,_ x:CGFloat,_ y:CGFloat,_ color:NSColor,_ size:CGFloat,_ mono:Bool=false) {
    let font:NSFont=mono ? .monospacedSystemFont(ofSize:size,weight:.semibold) : .systemFont(ofSize:size,weight:.bold)
    (s as NSString).draw(at:CGPoint(x:x,y:y),withAttributes:[.font:font,.foregroundColor:color])
}
for idx in 0..<(frameCount*names.count) {
    while !input.isReadyForMoreMediaData {
        if let error=film.error {throw error}
        try await Task.sleep(nanoseconds:4_000_000)
    }
    autoreleasepool {
        let i=idx/frameCount, n=idx%frameCount
        let file=String(format:"%d-%04d.jpg",i,n)
        var buffer:CVPixelBuffer?
        precondition(CVPixelBufferPoolCreatePixelBuffer(nil,adaptor.pixelBufferPool!,&buffer)==kCVReturnSuccess)
        let b=buffer!
        CVPixelBufferLockBaseAddress(b,[])
        let gc=CGContext(data:CVPixelBufferGetBaseAddress(b),width:w,height:h,bitsPerComponent:8,bytesPerRow:CVPixelBufferGetBytesPerRow(b),space:cs,bitmapInfo:CGBitmapInfo.byteOrder32Little.rawValue | CGImageAlphaInfo.premultipliedFirst.rawValue)!
        gc.setFillColor(red:0.036,green:0.061,blue:0.118,alpha:1)
        gc.fill(CGRect(x:0,y:0,width:w,height:h))
        let paths = chase ? [new.appendingPathComponent("play"+file)] :
            [old.appendingPathComponent("before"+file),new.appendingPathComponent("after"+file)]
        for (i,path) in paths.enumerated() {
            let source=CGImageSourceCreateWithURL(path as CFURL,nil)!
            let image=CGImageSourceCreateImageAtIndex(source,0,nil)!
            let width=chase ? image.width : image.height
            let panel=image.cropping(to:CGRect(x:(image.width-width)/2,y:0,width:width,height:image.height))!
            gc.draw(panel,in:CGRect(x:i*720,y:0,width:chase ? w : 720,height:720))
        }
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current=NSGraphicsContext(cgContext:gc,flipped:false)
        if chase {
            title("MATCH CAMERA   /   0.13",26,746,mint,17,true)
        } else {
            title("BEFORE   /   0.12",26,746,grey,17,true)
            title("AFTER   /   0.13",746,746,mint,17,true)
        }
        let action=n<36 ? "IDLE" : n<62 ? "WALK" : n<103 ? "SPRINT & TURN" : n<126 ? "BRAKE" : n<145 ? "JUMP" : n<167 ? "LAND" : n<195 ? "STRIKE" : n<216 ? "SIGNATURE" : n<360 ? "LONG IDLE" : "REAR VIEW"
        title(String(format:"%02d",i+1)+"    "+names[i],500,742,.white,24)
        let phase=n<125 ? "IDLE" : n<154 ? "WALK" : n<170 ? "RUN" : n<190 ? "SPRINT" : n<211 ? "JUMP" : "RECOVER"
        title(chase ? phase : action,CGFloat(w-224),746,.white,17,true)
        NSGraphicsContext.restoreGraphicsState()
        gc.setFillColor(mint.cgColor)
        gc.fill(CGRect(x:0.0,y:720.0,width:CGFloat(w)*CGFloat(n+1)/CGFloat(frameCount),height:3.0))
        gc.setFillColor(red:0.05,green:0.073,blue:0.119,alpha:1)
        if !chase { gc.fill(CGRect(x:719,y:0,width:2,height:720)) }
        CVPixelBufferUnlockBaseAddress(b,[])
        precondition(adaptor.append(b,withPresentationTime:CMTime(value:Int64(idx),timescale:30)))
    }
}
input.markAsFinished()
await film.finishWriting()
if let error=film.error {throw error}
let check=AVURLAsset(url:dest)
let tracks=try await check.loadTracks(withMediaType:.video)
let duration=try await check.load(.duration)
let size=try await tracks[0].load(.naturalSize)
let count=frameCount*names.count
precondition(tracks.count==1 && abs(duration.seconds-Double(count)/30)<0.001)
precondition(size==CGSize(width:w,height:h))
print("Frames",count,"seconds",duration.seconds,"tracks",tracks.count,"size",size)
