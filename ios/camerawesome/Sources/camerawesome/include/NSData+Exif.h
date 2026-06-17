//
//  UIImage+Exif.h
//  camerawesome
//
//  Created by Dimitri Dessus on 30/09/2022.
//  Modified from: https://github.com/Nikita2k/SimpleExif

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@class ExifContainer;

@interface NSData (Exif)

- (NSData *)addExif:(ExifContainer *)container;
- (NSData *)addExif:(ExifContainer *)container preservingMetadata:(nullable NSDictionary *)originalMetadata;
- (NSData *)addExif:(ExifContainer *)container
 preservingMetadata:(nullable NSDictionary *)originalMetadata
        orientation:(nullable NSNumber *)orientation;

+ (NSDictionary *)metadataFromImageData:(NSData *)imageData;
+ (NSDictionary *)metadataByMergingOriginalMetadata:(nullable NSDictionary *)originalMetadata
                                     withExifContainer:(ExifContainer *)container;
+ (NSDictionary *)metadataByMergingOriginalMetadata:(nullable NSDictionary *)originalMetadata
                                     withExifContainer:(ExifContainer *)container
                                           orientation:(nullable NSNumber *)orientation;

@end

NS_ASSUME_NONNULL_END
