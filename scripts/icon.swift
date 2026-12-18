import AppKit
let root = "build/SpacialBridge.iconset"
try FileManager.default.createDirectory(atPath:root,withIntermediateDirectories:true)
func color(_ r:CGFloat,_ g:CGFloat,_ b:CGFloat)->NSColor {
    NSColor(srgbRed:r/255,green:g/255,blue:b/255,alpha:1)
}
for base in [16,32,128,256,512] {
    for scale in [1,2] {
        let n=base*scale
        let bitmap=NSBitmapImageRep(bitmapDataPlanes:nil,pixelsWide:n,pixelsHigh:n,bitsPerSample:8,samplesPerPixel:4,hasAlpha:true,isPlanar:false,colorSpaceName:.deviceRGB,bytesPerRow:0,bitsPerPixel:0)!
        NSGraphicsContext.current=NSGraphicsContext(bitmapImageRep:bitmap)
        let t=NSAffineTransform()
        t.scale(by:CGFloat(n)/1024)
        t.concat()
        let tile=NSBezierPath(roundedRect:NSRect(x:94,y:94,width:836,height:836),xRadius:192,yRadius:192)
        NSGradient(colors:[color(10,17,40),color(17,44,76),color(18,81,95)])!.draw(in:tile,angle:70)
        let mint=color(105,247,214),blue=color(102,190,255)
        for i in 0..<2 {
            let path=NSBezierPath()
            let sign:CGFloat=i==0 ? 1 : -1
            path.move(to:NSPoint(x:202,y:512+sign*123))
            path.curve(to:NSPoint(x:822,y:512+sign*123),controlPoint1:NSPoint(x:310,y:512+sign*376),controlPoint2:NSPoint(x:714,y:512+sign*376))
            (i==0 ? mint:blue).setStroke()
            path.lineWidth=52;path.lineCapStyle = .round;path.stroke()
        }
        for (i,h) in [82,176,320,204,404,260,116].enumerated(){
            let bar=NSBezierPath(roundedRect:NSRect(x:217+i*88,y:512-h/2,width:62,height:h),xRadius:31,yRadius:31)
            NSGradient(starting:blue,ending:mint)!.draw(in:bar,angle:90)
        }
        NSGraphicsContext.current=nil
        let png=bitmap.representation(using:.png,properties:[:])!
        try png.write(to:URL(fileURLWithPath:"\(root)/icon_\(base)x\(base)\(scale==2 ? "@2x":"").png"))
        if n==256 && scale==1 {try png.write(to:URL(fileURLWithPath:"assets/icon.png"))}
    }
}
