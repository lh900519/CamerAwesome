//
//  UIImage+Exif.m
//  camerawesome
//
//  Created by Dimitri Dessus on 30/09/2022.
//

#import "NSData+Exif.h"

#import <ImageIO/ImageIO.h>
#import "NSData+Exif.h"
#import "ExifContainer.h"

@implementation NSData (Exif)

- (NSData *)addExif:(ExifContainer *)container {
  return [self addExif:container preservingMetadata:nil];
}

- (NSData *)addExif:(ExifContainer *)container preservingMetadata:(nullable NSDictionary *)originalMetadata {
  return [self addExif:container preservingMetadata:originalMetadata orientation:nil];
}

- (NSData *)addExif:(ExifContainer *)container
 preservingMetadata:(nullable NSDictionary *)originalMetadata
        orientation:(nullable NSNumber *)orientation {
  CGImageSourceRef source = CGImageSourceCreateWithData((__bridge CFDataRef) self, NULL);
  if (!source) {
    NSLog(@"Error: Could not create image source");
    return self;
  }
  
  CFStringRef UTI = CGImageSourceGetType(source);
  if (!UTI) {
    NSLog(@"Error: Could not read image type");
    CFRelease(source);
    return self;
  }
  
  NSMutableData *dest_data = [NSMutableData data];
  CGImageDestinationRef destination = CGImageDestinationCreateWithData((__bridge CFMutableDataRef)dest_data, UTI, 1, NULL);
  
  if (!destination) {
    NSLog(@"Error: Could not create image destination");
    CFRelease(source);
    return self;
  }
  
  NSDictionary *metadata = [NSData metadataByMergingOriginalMetadata:originalMetadata
                                                  withExifContainer:container
                                                        orientation:orientation];
  CGImageDestinationAddImageFromSource(destination, source, 0, (__bridge CFDictionaryRef) metadata);
  BOOL success = NO;
  success = CGImageDestinationFinalize(destination);
  
  if (!success) {
    NSLog(@"Error: Could not create data from image destination");
  }
  
  CFRelease(destination);
  CFRelease(source);
  
  if (!success) {
    return self;
  }
  
  return dest_data;
}

+ (NSDictionary *)metadataFromImageData:(NSData *)imageData {
  if (!imageData) {
    return @{};
  }
  
  CGImageSourceRef source = CGImageSourceCreateWithData((__bridge CFDataRef) imageData, NULL);
  if (!source) {
    return @{};
  }
  
  NSDictionary *metadata = CFBridgingRelease(CGImageSourceCopyPropertiesAtIndex(source, 0, NULL));
  CFRelease(source);
  
  return metadata ?: @{};
}

+ (NSDictionary *)metadataByMergingOriginalMetadata:(nullable NSDictionary *)originalMetadata
                                     withExifContainer:(ExifContainer *)container {
  return [self metadataByMergingOriginalMetadata:originalMetadata
                              withExifContainer:container
                                    orientation:nil];
}

+ (NSDictionary *)metadataByMergingOriginalMetadata:(nullable NSDictionary *)originalMetadata
                                     withExifContainer:(ExifContainer *)container
                                           orientation:(nullable NSNumber *)orientation {
  NSMutableDictionary *metadata = [self mutableDeepCopyDictionary:originalMetadata ?: @{}];
  [self updateProcessedImageMetadata:metadata orientation:orientation];
  [self mergeDictionary:container.exifData intoDictionary:metadata];
  return [metadata copy];
}

+ (NSMutableDictionary *)mutableDeepCopyDictionary:(NSDictionary *)dictionary {
  NSMutableDictionary *mutableDictionary = [[NSMutableDictionary alloc] initWithCapacity:dictionary.count];
  
  [dictionary enumerateKeysAndObjectsUsingBlock:^(id key, id obj, BOOL *stop) {
    if ([obj isKindOfClass:[NSDictionary class]]) {
      mutableDictionary[key] = [self mutableDeepCopyDictionary:obj];
    } else {
      mutableDictionary[key] = obj;
    }
  }];
  
  return mutableDictionary;
}

+ (void)mergeDictionary:(NSDictionary *)source intoDictionary:(NSMutableDictionary *)destination {
  [source enumerateKeysAndObjectsUsingBlock:^(id key, id obj, BOOL *stop) {
    id existingValue = destination[key];
    
    if ([existingValue isKindOfClass:[NSDictionary class]] && [obj isKindOfClass:[NSDictionary class]]) {
      NSMutableDictionary *nestedDestination = [existingValue isKindOfClass:[NSMutableDictionary class]]
          ? existingValue
          : [self mutableDeepCopyDictionary:existingValue];
      [self mergeDictionary:obj intoDictionary:nestedDestination];
      destination[key] = nestedDestination;
    } else {
      destination[key] = obj;
    }
  }];
}

+ (void)updateProcessedImageMetadata:(NSMutableDictionary *)metadata orientation:(nullable NSNumber *)orientation {
  [metadata removeObjectForKey:(NSString *)kCGImagePropertyPixelWidth];
  [metadata removeObjectForKey:(NSString *)kCGImagePropertyPixelHeight];
  
  if (orientation) {
    metadata[(NSString *)kCGImagePropertyOrientation] = orientation;
  } else {
    [metadata removeObjectForKey:(NSString *)kCGImagePropertyOrientation];
  }
}

@end
