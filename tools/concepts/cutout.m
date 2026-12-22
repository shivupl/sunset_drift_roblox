// Cuts a painted car (or any one thing) out of its plain floor on this Mac,
// with Apple's Vision subject mask (macOS 14 on), trimmed to the thing:
//   clang -fobjc-arc -framework Cocoa -framework Vision -framework CoreImage tools/concepts/cutout.m -o /tmp/cutout
//   /tmp/cutout in.png out.png <widest side, px>
// 0 for the side: the whole frame at its own size, for ground_shadow.swift.
// Used for the packs' cars (2026-12-22), when Replicate had no credit. The
// calls are declared here because this Mac's SDK (13.3) is older than them.
#import <Cocoa/Cocoa.h>
#import <CoreImage/CoreImage.h>
#import <Vision/Vision.h>

@interface NSObject (SubjectMask)
- (NSIndexSet *)allInstances;
- (CVPixelBufferRef)generateMaskedImageOfInstances:(NSIndexSet *)instances fromRequestHandler:(VNImageRequestHandler *)handler croppedToInstancesExtent:(BOOL)crop error:(NSError **)error;
@end

int main(int argc, char **argv) {
	@autoreleasepool {
		if (argc < 4) { fprintf(stderr, "usage: cutout in out px\n"); return 1; }
		CIImage *src = [CIImage imageWithContentsOfURL:[NSURL fileURLWithPath:@(argv[1])]];
		VNImageRequestHandler *handler = [[VNImageRequestHandler alloc] initWithCIImage:src options:@{}];
		VNRequest *request = [[NSClassFromString(@"VNGenerateForegroundInstanceMaskRequest") alloc] init];
		NSError *err = nil;
		[handler performRequests:@[ request ] error:&err];
		id seen = request.results.firstObject;
		if (!seen) { NSLog(@"nothing found: %@", err); return 1; }
		CVPixelBufferRef buf = [seen generateMaskedImageOfInstances:[seen allInstances] fromRequestHandler:handler croppedToInstancesExtent:(atof(argv[3]) > 0) error:&err];
		CIImage *img = [CIImage imageWithCVPixelBuffer:buf];
		CGFloat k = atof(argv[3]) > 0 ? atof(argv[3]) / MAX(img.extent.size.width, img.extent.size.height) : 1;
		img = [img imageByApplyingFilter:@"CILanczosScaleTransform" withInputParameters:@{ @"inputScale" : @(k), @"inputAspectRatio" : @1.0 }];
		CGColorSpaceRef sp = CGColorSpaceCreateWithName(kCGColorSpaceSRGB);
		CGImageRef cg = [[CIContext context] createCGImage:img fromRect:CGRectIntegral(img.extent) format:kCIFormatRGBA8 colorSpace:sp];
		[[[[NSBitmapImageRep alloc] initWithCGImage:cg] representationUsingType:NSBitmapImageFileTypePNG properties:@{}] writeToFile:@(argv[2]) atomically:YES];
		printf("%s %zu x %zu\n", argv[2], CGImageGetWidth(cg), CGImageGetHeight(cg));
	}
	return 0;
}
