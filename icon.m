#import <AppKit/AppKit.h>
int main(int argc, const char *argv[]) { @autoreleasepool {
    NSBitmapImageRep *rep = [[NSBitmapImageRep alloc] initWithBitmapDataPlanes:NULL pixelsWide:1024 pixelsHigh:1024 bitsPerSample:8 samplesPerPixel:4 hasAlpha:YES isPlanar:NO colorSpaceName:NSCalibratedRGBColorSpace bytesPerRow:0 bitsPerPixel:0];
    [NSGraphicsContext saveGraphicsState];
    [NSGraphicsContext setCurrentContext:[NSGraphicsContext graphicsContextWithBitmapImageRep:rep]];
    NSBezierPath *shape = [NSBezierPath bezierPathWithRoundedRect:NSMakeRect(60,60,904,904) xRadius:205 yRadius:205];
    NSGradient *gradient = [[NSGradient alloc] initWithStartingColor:[NSColor colorWithRed:0.08 green:0.27 blue:0.48 alpha:1] endingColor:[NSColor colorWithRed:0.15 green:0.64 blue:0.70 alpha:1]];
    [gradient drawInBezierPath:shape angle:45];
    [[NSColor colorWithWhite:1 alpha:0.96] setStroke];
    NSBezierPath *face = [NSBezierPath bezierPathWithOvalInRect:NSMakeRect(228,270,568,568)];
    face.lineWidth = 24; [face stroke];
    NSBezierPath *hands = [NSBezierPath bezierPath]; hands.lineWidth=30; hands.lineCapStyle=NSLineCapStyleRound;
    [hands moveToPoint:NSMakePoint(512,554)]; [hands lineToPoint:NSMakePoint(512,738)];
    [hands moveToPoint:NSMakePoint(512,554)]; [hands lineToPoint:NSMakePoint(661,475)]; [hands stroke];
    NSDictionary *attributes = @{NSFontAttributeName:[NSFont systemFontOfSize:78 weight:NSFontWeightSemibold], NSForegroundColorAttributeName:NSColor.whiteColor};
    NSString *title=@"上海时间"; NSSize size=[title sizeWithAttributes:attributes];
    [title drawAtPoint:NSMakePoint((1024-size.width)/2,136) withAttributes:attributes];
    [NSGraphicsContext restoreGraphicsState];
    [[rep representationUsingType:NSBitmapImageFileTypePNG properties:@{}] writeToFile:[NSString stringWithUTF8String:argv[1]] atomically:YES];
} return 0; }
