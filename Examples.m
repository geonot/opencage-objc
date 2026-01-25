//
//  Examples.m
//  OpenCage Geocoding API - Objective-C SDK Examples
//
//  Demonstrates various usage patterns and integration scenarios
//  for the OpenCage Objective-C SDK
//

#import <Foundation/Foundation.h>
#import "OpenCageGeocoding.h"

// Set your API key here or in Info.plist under OCOpenCageAPIKey
static NSString * const kExampleAPIKey = @"your-api-key-here";

@interface Examples : NSObject
+ (void)runAllExamples;
@end

@implementation Examples

+ (void)runAllExamples {
    NSLog(@"🌍 OpenCage Geocoding API - Objective-C SDK Examples");
    NSLog(@"==================================================");
    
    // Check API key
    NSString *apiKey = kExampleAPIKey;
    if (!apiKey || [apiKey isEqualToString:@"your-api-key-here"]) {
        apiKey = [[NSBundle mainBundle] objectForInfoDictionaryKey:@"OCOpenCageAPIKey"];
    }
    
    if (!apiKey) {
        NSLog(@"❌ Please set your API key in Examples.m or Info.plist under OCOpenCageAPIKey");
        NSLog(@"   Get a free API key at: https://opencagedata.com/users/sign_up");
        return;
    }
    
    // Run examples
    [self example1_BasicForwardGeocoding:apiKey];
}

#pragma mark - Example 1: Basic Forward Geocoding

+ (void)example1_BasicForwardGeocoding:(NSString *)apiKey {
    NSLog(@"\n📍 Example 1: Basic Forward Geocoding");
    NSLog(@"------------------------------------");
    
    OCOpenCageClient *client = [[OCOpenCageClient alloc] initWithAPIKey:apiKey];
    
    NSArray *addresses = @[
        @"Berlin, Germany",
        @"Tokyo, Japan",
        @"New York, USA",
        @"Sydney, Australia"
    ];
    
    dispatch_group_t group = dispatch_group_create();
    
    for (NSString *address in addresses) {
        dispatch_group_enter(group);
        
        NSLog(@"🔍 Geocoding: %@", address);
        [client forwardGeocodeQuery:address completion:^(OCGeocodingResponse *response, NSError *error) {
            if (error) {
                NSLog(@"❌ Error: %@", error.localizedDescription);
            } else if (response.firstResult) {
                OCGeocodingResult *result = response.firstResult;
                NSLog(@"✅ Result: %@ (%@)", result.location, result.formattedAddress);
                NSLog(@"   Confidence: %ld", (long)result.confidence);
            } else {
                NSLog(@"❌ No results found");
            }
            
            dispatch_group_leave(group);
        }];
    }
    
    dispatch_group_wait(group, DISPATCH_TIME_FOREVER);
    
    [self example2_BasicReverseGeocoding:apiKey afterDelay:1.0];
}

#pragma mark - Example 2: Basic Reverse Geocoding

+ (void)example2_BasicReverseGeocoding:(NSString *)apiKey afterDelay:(NSTimeInterval)delay {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delay * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        NSLog(@"\n🏠 Example 2: Basic Reverse Geocoding");
        NSLog(@"------------------------------------");
        
        OCOpenCageClient *client = [[OCOpenCageClient alloc] initWithAPIKey:apiKey];
        
        NSArray *locations = @[
            [OCGeoPoint geoPointWithLatitude:52.520008 longitude:13.404954],  // Berlin
            [OCGeoPoint geoPointWithLatitude:35.6762 longitude:139.6503],     // Tokyo
            [OCGeoPoint geoPointWithLatitude:40.7589 longitude:-73.9851],     // New York
            [OCGeoPoint geoPointWithLatitude:-33.8688 longitude:151.2093]     // Sydney
        ];
        
        dispatch_group_t group = dispatch_group_create();
        
        for (OCGeoPoint *location in locations) {
            dispatch_group_enter(group);
            
            NSLog(@"🔍 Reverse geocoding: %@", location);
            [client reverseGeocodeGeoPoint:location completion:^(OCGeocodingResponse *response, NSError *error) {
                if (error) {
                    NSLog(@"❌ Error: %@", error.localizedDescription);
                } else if (response.firstResult) {
                    NSLog(@"✅ Result: %@", response.firstResult.formattedAddress);
                    NSLog(@"   Confidence: %ld", (long)response.firstResult.confidence);
                } else {
                    NSLog(@"❌ No results found");
                }
                
                dispatch_group_leave(group);
            }];
        }
        
        dispatch_group_wait(group, DISPATCH_TIME_FOREVER);
        
        [self example3_ConvenienceMethods:apiKey afterDelay:1.0];
    });
}

#pragma mark - Example 3: Convenience Methods

+ (void)example3_ConvenienceMethods:(NSString *)apiKey afterDelay:(NSTimeInterval)delay {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delay * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        NSLog(@"\n⚡ Example 3: Using Convenience Methods");
        NSLog(@"-------------------------------------");
        
        OCOpenCageClient *client = [[OCOpenCageClient alloc] initWithAPIKey:apiKey];
        
        // Get coordinates for an address
        NSLog(@"🔍 Getting coordinates for '1600 Amphitheatre Parkway, Mountain View, CA'");
        [client coordinatesForAddress:@"1600 Amphitheatre Parkway, Mountain View, CA" 
                           completion:^(OCGeoPoint *coordinate, NSError *error) {
            if (error) {
                NSLog(@"❌ Error: %@", error.localizedDescription);
            } else if (coordinate) {
                NSLog(@"✅ Coordinates: %@", coordinate);
                
                // Now get address for those coordinates
                NSLog(@"🔍 Getting address for coordinates: %@", coordinate);
                [client addressForGeoPoint:coordinate completion:^(NSString *address, NSError *error) {
                    if (error) {
                        NSLog(@"❌ Error: %@", error.localizedDescription);
                    } else if (address) {
                        NSLog(@"✅ Address: %@", address);
                    } else {
                        NSLog(@"❌ No address found");
                    }
                    
                    [self example4_ConnectivityTest:apiKey afterDelay:1.0];
                }];
            } else {
                NSLog(@"❌ No coordinates found");
                [self example4_ConnectivityTest:apiKey afterDelay:1.0];
            }
        }];
    });
}

#pragma mark - Example 4: Connectivity Test

+ (void)example4_ConnectivityTest:(NSString *)apiKey afterDelay:(NSTimeInterval)delay {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delay * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        NSLog(@"\n🔍 Example 4: Testing API Connectivity");
        NSLog(@"-------------------------------------");
        
        OCOpenCageClient *client = [[OCOpenCageClient alloc] initWithAPIKey:apiKey];
        
        [client testConnectivityWithCompletion:^(BOOL isReachable, NSError *error) {
            if (error) {
                NSLog(@"❌ Connectivity test failed: %@", error.localizedDescription);
            } else {
                NSLog(@"%@ API is %@", isReachable ? @"✅" : @"❌", isReachable ? @"reachable" : @"unreachable");
            }
            
            [self example5_DetailedResponseAnalysis:apiKey afterDelay:1.0];
        }];
    });
}

#pragma mark - Example 5: Detailed Response Analysis

+ (void)example5_DetailedResponseAnalysis:(NSString *)apiKey afterDelay:(NSTimeInterval)delay {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delay * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        NSLog(@"\n🔬 Example 5: Detailed Response Analysis");
        NSLog(@"---------------------------------------");
        
        OCOpenCageClient *client = [[OCOpenCageClient alloc] initWithAPIKey:apiKey];
        NSString *query = @"Big Ben, London, UK";
        
        NSLog(@"🔍 Analyzing detailed response for: %@", query);
        
        [client forwardGeocodeQuery:query limit:1 language:nil completion:^(OCGeocodingResponse *response, NSError *error) {
            if (error) {
                NSLog(@"❌ Error: %@", error.localizedDescription);
            } else if (response.firstResult) {
                OCGeocodingResult *result = response.firstResult;
                
                NSLog(@"📊 Detailed Information:");
                NSLog(@"  Formatted Address: %@", result.formattedAddress);
                NSLog(@"  Coordinates: %@", result.location);
                NSLog(@"  Confidence: %ld", (long)result.confidence);
                
                if (result.components) {
                    NSLog(@"  Address Components:");
                    NSLog(@"    Country: %@", result.components.country);
                    NSLog(@"    Country Code: %@", result.components.countryCode);
                    NSLog(@"    City: %@", result.components.city);
                    NSLog(@"    Road: %@", result.components.road);
                    NSLog(@"    Postcode: %@", result.components.postcode);
                }
                
                NSLog(@"  Total Results Available: %ld", (long)response.totalResults);
            } else {
                NSLog(@"❌ No results found");
            }
            
            [self example6_BatchProcessing:apiKey afterDelay:1.0];
        }];
    });
}

#pragma mark - Example 6: Batch Processing

+ (void)example6_BatchProcessing:(NSString *)apiKey afterDelay:(NSTimeInterval)delay {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delay * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        NSLog(@"\n📁 Example 6: Batch Processing");
        NSLog(@"------------------------------");
        
        OCOpenCageClient *client = [[OCOpenCageClient alloc] initWithAPIKey:apiKey];
        
        // Batch forward geocoding
        NSLog(@"🔄 Batch forward geocoding...");
        NSArray *addresses = @[
            @"Berlin, Germany",
            @"Paris, France",
            @"London, UK",
            @"Rome, Italy",
            @"Madrid, Spain"
        ];
        
        [client batchForwardGeocodeAddresses:addresses
                       delayBetweenRequests:0.2
                              progressBlock:^(NSUInteger completed, NSUInteger total) {
            NSLog(@"Progress: %lu/%lu", (unsigned long)completed, (unsigned long)total);
        } completion:^(NSDictionary<NSString *,OCGeoPoint *> *results, NSError *error) {
            if (error) {
                NSLog(@"❌ Batch processing error: %@", error.localizedDescription);
            } else {
                NSLog(@"📋 Forward Geocoding Results:");
                for (NSString *address in results) {
                    OCGeoPoint *coordinate = results[address];
                    NSLog(@"  %@ → %@", address, coordinate);
                }
            }
            
            [self example7_ErrorHandling:apiKey afterDelay:1.0];
        }];
    });
}

#pragma mark - Example 7: Error Handling

+ (void)example7_ErrorHandling:(NSString *)apiKey afterDelay:(NSTimeInterval)delay {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delay * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        NSLog(@"\n🚨 Example 7: Error Handling");
        NSLog(@"----------------------------");
        
        OCOpenCageClient *client = [[OCOpenCageClient alloc] initWithAPIKey:apiKey];
        
        // Test with invalid address
        NSLog(@"🔍 Testing with invalid address...");
        [client forwardGeocodeQuery:@"ThisIsNotARealAddressAnywhere12345" completion:^(OCGeocodingResponse *response, NSError *error) {
            if (error) {
                NSLog(@"✅ Correctly caught error: %@", error.localizedDescription);
            } else if (!response.firstResult) {
                NSLog(@"✅ Correctly handled: No results found for invalid address");
            } else {
                NSLog(@"ℹ️ Unexpected result found");
            }
            
            // Test with invalid coordinates
            NSLog(@"🔍 Testing with invalid coordinates...");
            [client reverseGeocodeLatitude:999 longitude:999 completion:^(OCGeocodingResponse *response, NSError *error) {
                if (error) {
                    NSLog(@"✅ Correctly caught coordinate validation error: %@", error.localizedDescription);
                } else {
                    NSLog(@"ℹ️ Request completed (may return no results)");
                }
                
                [self example8_StaticHelpers:apiKey afterDelay:1.0];
            }];
        }];
    });
}

#pragma mark - Example 8: Static Helper Methods

+ (void)example8_StaticHelpers:(NSString *)apiKey afterDelay:(NSTimeInterval)delay {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delay * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        NSLog(@"\n⚡ Example 8: Static Helper Methods");
        NSLog(@"----------------------------------");
        
        // Quick geocoding without creating client instance
        NSLog(@"🔍 Using static helper for quick geocoding...");
        
        [OCOpenCageGeocoding coordinatesForAddress:@"Eiffel Tower, Paris"
                                            apiKey:apiKey
                                        completion:^(OCGeoPoint *coordinate, NSError *error) {
            if (error) {
                NSLog(@"❌ Error: %@", error.localizedDescription);
            } else if (coordinate) {
                NSLog(@"✅ Eiffel Tower coordinates: %@", coordinate);
                
                [OCOpenCageGeocoding addressForLatitude:coordinate.latitude
                                              longitude:coordinate.longitude
                                                 apiKey:apiKey
                                             completion:^(NSString *address, NSError *error) {
                    if (error) {
                        NSLog(@"❌ Error: %@", error.localizedDescription);
                    } else if (address) {
                        NSLog(@"✅ Reverse geocoded address: %@", address);
                    }
                    
                    [self example9_ConfigurationOptions:apiKey afterDelay:1.0];
                }];
            } else {
                NSLog(@"❌ No coordinates found");
                [self example9_ConfigurationOptions:apiKey afterDelay:1.0];
            }
        }];
    });
}

#pragma mark - Example 9: Configuration Options

+ (void)example9_ConfigurationOptions:(NSString *)apiKey afterDelay:(NSTimeInterval)delay {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delay * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        NSLog(@"\n🔧 Example 9: Configuration Options");
        NSLog(@"-----------------------------------");
        
        // Configure client for specific use case
        OCOpenCageConfiguration *config = [[OCOpenCageConfiguration alloc] initWithAPIKey:apiKey];
        config.timeoutInterval = 60.0;
        config.defaultLanguage = @"en";
        config.defaultLimit = 5;
        config.userAgent = @"MyiOSApp/1.0.0";
        config.prettyPrint = YES;
        config.noAnnotations = NO;
        
        OCOpenCageClient *client = [[OCOpenCageClient alloc] initWithConfiguration:config];
        
        NSLog(@"🔧 Using custom configuration:");
        NSLog(@"   Timeout: %.1f seconds", config.timeoutInterval);
        NSLog(@"   Default Language: %@", config.defaultLanguage);
        NSLog(@"   Default Limit: %ld", (long)config.defaultLimit);
        NSLog(@"   User Agent: %@", config.userAgent);
        NSLog(@"   Pretty Print: %@", config.prettyPrint ? @"YES" : @"NO");
        
        [client forwardGeocodeQuery:@"Apple Park, Cupertino, CA" completion:^(OCGeocodingResponse *response, NSError *error) {
            if (error) {
                NSLog(@"❌ Error: %@", error.localizedDescription);
            } else if (response.firstResult) {
                NSLog(@"✅ Apple Park: %@ (%@)", response.firstResult.location, response.firstResult.formattedAddress);
            } else {
                NSLog(@"❌ No results found");
            }
            
            NSLog(@"\n🎉 All examples completed!");
            NSLog(@"\n💡 Integration Tips:");
            NSLog(@"   • Always handle errors appropriately");
            NSLog(@"   • Respect API rate limits");
            NSLog(@"   • Cache results when possible");
            NSLog(@"   • Use batch operations for multiple requests");
            NSLog(@"   • Monitor your API usage");
            NSLog(@"\n📚 Learn more: https://opencagedata.com/api");
        }];
    });
}

@end

#pragma mark - Main Function

int main(int argc, const char * argv[]) {
    @autoreleasepool {
        [Examples runAllExamples];
        
        // Keep the program running to see all async operations complete
        [[NSRunLoop currentRunLoop] run];
    }
    return 0;
}