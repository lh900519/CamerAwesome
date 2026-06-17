#import <Foundation/Foundation.h>
#import <ImageIO/ImageIO.h>

#import "ExifContainer.h"
#import "NSData+Exif.h"

static void CAAssert(BOOL condition, NSString *message) {
  if (!condition) {
    NSLog(@"Assertion failed: %@", message);
    exit(1);
  }
}

int main(int argc, const char * argv[]) {
  @autoreleasepool {
    NSString *exifKey = (NSString *)kCGImagePropertyExifDictionary;
    NSString *tiffKey = (NSString *)kCGImagePropertyTIFFDictionary;
    NSString *gpsKey = (NSString *)kCGImagePropertyGPSDictionary;
    
    NSDictionary *originalMetadata = @{
      exifKey: @{
        (NSString *)kCGImagePropertyExifISOSpeedRatings: @[@100],
        (NSString *)kCGImagePropertyExifExposureTime: @0.01
      },
      tiffKey: @{
        (NSString *)kCGImagePropertyTIFFMake: @"OriginalMake",
        (NSString *)kCGImagePropertyTIFFModel: @"OriginalModel"
      },
      gpsKey: @{
        (NSString *)kCGImagePropertyGPSAltitude: @123
      },
      (NSString *)kCGImagePropertyPixelWidth: @4000,
      (NSString *)kCGImagePropertyPixelHeight: @3000,
      (NSString *)kCGImagePropertyOrientation: @6
    };
    
    ExifContainer *container = [[ExifContainer alloc] init];
    [container addCreationDate:[NSDate dateWithTimeIntervalSince1970:0]];
    [container addDescription:@"CamerAwesome description"];
    
    NSDictionary *mergedMetadata = [NSData metadataByMergingOriginalMetadata:originalMetadata
                                                           withExifContainer:container
                                                                 orientation:@6];
    NSDictionary *mergedExif = mergedMetadata[exifKey];
    NSDictionary *mergedTiff = mergedMetadata[tiffKey];
    NSDictionary *mergedGps = mergedMetadata[gpsKey];
    
    CAAssert([mergedExif[(NSString *)kCGImagePropertyExifISOSpeedRatings] isEqual:@[@100]],
             @"Original EXIF ISO should be preserved");
    CAAssert([mergedExif[(NSString *)kCGImagePropertyExifExposureTime] isEqual:@0.01],
             @"Original EXIF exposure time should be preserved");
    CAAssert(mergedExif[(NSString *)kCGImagePropertyExifDateTimeOriginal] != nil,
             @"Plugin EXIF creation date should be added");
    CAAssert([mergedTiff[(NSString *)kCGImagePropertyTIFFMake] isEqual:@"OriginalMake"],
             @"Original TIFF make should be preserved");
    CAAssert([mergedTiff[(NSString *)kCGImagePropertyTIFFImageDescription] isEqual:@"CamerAwesome description"],
             @"Plugin TIFF description should be added");
    CAAssert([mergedGps[(NSString *)kCGImagePropertyGPSAltitude] isEqual:@123],
             @"Original GPS altitude should be preserved");
    CAAssert(mergedMetadata[(NSString *)kCGImagePropertyPixelWidth] == nil,
             @"Original pixel width should not be copied after image processing");
    CAAssert(mergedMetadata[(NSString *)kCGImagePropertyPixelHeight] == nil,
             @"Original pixel height should not be copied after image processing");
    CAAssert([mergedMetadata[(NSString *)kCGImagePropertyOrientation] isEqual:@6],
             @"Final metadata orientation should come from processed image orientation");
  }
  
  return 0;
}
