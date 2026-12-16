// Check container timing and decode the sound and one image per location.
import Foundation
import AVFoundation
import AppKit
let file = URL(fileURLWithPath: CommandLine.arguments[1])
let out = URL(fileURLWithPath: CommandLine.arguments[2],isDirectory:true)
let asset = AVURLAsset(url:file)
let picture = asset.tracks(withMediaType:.video)[0]
let sound = asset.tracks(withMediaType:.audio)[0]
print("Movie",picture.naturalSize,"fps",picture.nominalFrameRate,"duration",picture.timeRange.duration.seconds,"audio",sound.timeRange.duration.seconds)
precondition(abs(picture.timeRange.duration.seconds-64)<0.05)
precondition(abs(picture.timeRange.duration.seconds-sound.timeRange.duration.seconds)<0.06)
let reader=try AVAssetReader(asset:asset)
let output=AVAssetReaderTrackOutput(track:sound,outputSettings:[
 AVFormatIDKey:kAudioFormatLinearPCM,AVLinearPCMBitDepthKey:16,
 AVLinearPCMIsBigEndianKey:false, AVLinearPCMIsFloatKey:false,
 AVLinearPCMIsNonInterleaved:false])
reader.add(output)
precondition(reader.startReading())
var samples=0, peak=0, sum=0.0
while let sample=output.copyNextSampleBuffer(), let block=CMSampleBufferGetDataBuffer(sample) {
 var buffer = [Int16](repeating:0,count:CMBlockBufferGetDataLength(block)/2)
 buffer.withUnsafeMutableBytes { bytes in
   precondition(CMBlockBufferCopyDataBytes(block, atOffset:0, dataLength:bytes.count, destination:bytes.baseAddress!)==noErr)
 }
 for s in buffer {
  peak=max(peak,abs(Int(s)))
  sum+=Double(s)*Double(s)
 }
 samples+=buffer.count
}
print("Audio peak",peak,"RMS dBFS",20*log10(sqrt(sum/Double(samples))/32768))
precondition(reader.status == .completed && samples>0 && peak>100 && peak<32767)
let images=AVAssetImageGenerator(asset:asset)
images.appliesPreferredTrackTransform=true
images.requestedTimeToleranceBefore = .zero
images.requestedTimeToleranceAfter = .zero
let seconds = [2.0,5.5,8.5,11.5,14.5,17.5,20.5,24.0,27.5,30.5,33.5,36.5,39.5,43.0,46.5,49.5,52.5,55.5,58.0,60.0,62.5]
try FileManager.default.createDirectory(at:out,withIntermediateDirectories:true)
for (index,second) in seconds.enumerated(){
 let time = CMTime(seconds:second,preferredTimescale:30)
 let pic = try images.copyCGImage(at:time,actualTime:nil)
 precondition(pic.width==1280 && pic.height==720)
 let name=String(format:"%02d.jpg",index+1)
 try NSBitmapImageRep(cgImage:pic).representation(using:.jpeg,properties:[.compressionFactor:0.92])!.write(to:out.appendingPathComponent(name))
}
print("Decoded",seconds.count,"scenes")
