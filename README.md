# OpenCage Geocoding API - Objective-C SDK

A comprehensive, production-ready Objective-C SDK for the [OpenCage Geocoding API](https://opencagedata.com/api). Perfect for iOS and macOS applications that need reliable geocoding functionality with native Foundation patterns and block-based callbacks.

[![Version](https://img.shields.io/cocoapods/v/OpenCageGeocoding.svg?style=flat)](https://cocoapods.org/pods/OpenCageGeocoding)
[![License](https://img.shields.io/cocoapods/l/OpenCageGeocoding.svg?style=flat)](https://cocoapods.org/pods/OpenCageGeocoding)
[![Platform](https://img.shields.io/cocoapods/p/OpenCageGeocoding.svg?style=flat)](https://cocoapods.org/pods/OpenCageGeocoding)

## Features

- ✅ **Forward Geocoding**: Convert addresses to coordinates
- ✅ **Reverse Geocoding**: Convert coordinates to addresses  
- ✅ **Batch Processing**: Process multiple locations efficiently with progress tracking
- ✅ **Block-Based Callbacks**: Modern async patterns with completion blocks
- ✅ **Foundation Integration**: Native NSObject subclasses with proper memory management
- ✅ **Error Handling**: Comprehensive error types and handling
- ✅ **Thread Safe**: Safe for concurrent operations
- ✅ **iOS/macOS/tvOS/watchOS**: Universal platform support
- ✅ **ARC Compatible**: Automatic Reference Counting support
- ✅ **Comprehensive Documentation**: Full header documentation and examples

## Platform Support

- **iOS**: 11.0+
- **macOS**: 10.13+
- **tvOS**: 11.0+
- **watchOS**: 4.0+

## Installation

### CocoaPods

Add to your `Podfile`:

```ruby
pod 'OpenCageGeocoding', '~> 1.0'
```

Then run:

```bash
pod install
```

### Manual Integration

1. Download or clone the repository
2. Add `OpenCageGeocoding.h` and `OpenCageGeocoding.m` to your project
3. Import the header: `#import "OpenCageGeocoding.h"`

### Swift Package Manager

```swift
dependencies: [
    .package(url: "https://github.com/opencagedata/opencage-objc-sdk.git", from: "1.0.0")
]
```

## Quick Start

### Get Your API Key

Sign up for a free API key at [OpenCage Data](https://opencagedata.com/users/sign_up).

### Basic Usage

#### Import the SDK

```objc
#import "OpenCageGeocoding.h"
```

#### Forward Geocoding

```objc
// Initialize client
OCOpenCageClient *client = [[OCOpenCageClient alloc] initWithAPIKey:@"your-api-key-here"];

// Forward geocoding - address to coordinates
[client forwardGeocodeQuery:@"Berlin, Germany" completion:^(OCGeocodingResponse *response, NSError *error) {
    if (error) {
        NSLog(@"Error: %@", error.localizedDescription);
    } else if (response.firstResult) {
        OCGeoPoint *location = response.firstResult.location;
        NSLog(@"Berlin is at: %@", location); // Berlin is at: 52.520008,13.404954
    }
}];
```

#### Reverse Geocoding

```objc
// Reverse geocoding - coordinates to address
[client reverseGeocodeLatitude:52.520008 longitude:13.404954 completion:^(OCGeocodingResponse *response, NSError *error) {
    if (error) {
        NSLog(@"Error: %@", error.localizedDescription);
    } else if (response.firstResult) {
        NSString *address = response.firstResult.formattedAddress;
        NSLog(@"Address: %@", address); // Address: Berlin, Germany
    }
}];
```

#### Convenience Methods

```objc
// Get coordinates quickly
[client coordinatesForAddress:@"Paris, France" completion:^(OCGeoPoint *coordinate, NSError *error) {
    if (coordinate) {
        NSLog(@"Paris: %@", coordinate);
    }
}];

// Get address quickly  
[client addressForLatitude:48.8566 longitude:2.3522 completion:^(NSString *address, NSError *error) {
    if (address) {
        NSLog(@"Address: %@", address);
    }
}];
```

## Advanced Parameter Support

### Comprehensive Forward Geocoding

```objc
// Advanced forward geocoding with all parameters
NSDictionary *options = @{
    @"limit": @5,
    @"language": @"en",
    @"countrycode": @"us",
    @"bounds": @"40.7,-74.0,40.8,-73.9",
    @"proximity": @"40.7589,-73.9851",
    @"abbrv": @YES,
    @"min_confidence": @5,
    @"no_dedupe": @NO,
    @"no_record": @YES,
    @"roadinfo": @YES,
    @"add_request": @YES
};

[client forwardGeocodeAdvanced:@"coffee shop" options:options completion:^(OCGeocodingResponse *response, NSError *error) {
    if (response.results.count > 0) {
        for (OCGeocodingResult *result in response.results) {
            NSLog(@"Result: %@", result.formattedAddress);
            NSLog(@"Confidence: %ld", (long)result.confidence);
            NSLog(@"Coordinates: %@", result.location);
        }
    }
}];
```

### Comprehensive Reverse Geocoding

```objc
// Advanced reverse geocoding with options
NSDictionary *options = @{
    @"language": @"en",
    @"abbrv": @YES,
    @"no_record": @YES,
    @"roadinfo": @YES,
    @"add_request": @YES
};

[client reverseGeocodeAdvanced:40.7589 longitude:-73.9851 options:options completion:^(OCGeocodingResponse *response, NSError *error) {
    if (response.firstResult) {
        OCGeocodingResult *result = response.firstResult;
        NSLog(@"Address: %@", result.formattedAddress);
        NSLog(@"Components: %@", result.components);
    }
}];

// Using OCGeoPoint
OCGeoPoint *location = [[OCGeoPoint alloc] initWithLatitude:40.7589 longitude:-73.9851];
[client reverseGeocodeAdvancedGeoPoint:location options:options completion:^(OCGeocodingResponse *response, NSError *error) {
    // Handle response
}];
```

### Parameter Reference

**Advanced Forward Geocoding Options:**
- `limit` - Maximum number of results (NSNumber, 1-100)
- `language` - Language code (NSString, e.g., "en", "de", "fr")
- `countrycode` - Country codes (NSString or NSArray, e.g., "us" or @[@"us", @"ca"])
- `bounds` - Bounding box (NSString, "minlat,minlng,maxlat,maxlng")
- `proximity` - Bias coordinates (NSString, "lat,lng")
- `abbrv` - Abbreviated format (NSNumber/BOOL)
- `min_confidence` - Minimum confidence (NSNumber, 1-10)
- `no_dedupe` - Skip deduplication (NSNumber/BOOL)
- `no_record` - Skip logging (NSNumber/BOOL)
- `roadinfo` - Include road info (NSNumber/BOOL)
- `add_request` - Include request details (NSNumber/BOOL)

**Advanced Reverse Geocoding Options:**
- `language` - Language code (NSString)
- `abbrv` - Abbreviated format (NSNumber/BOOL)
- `no_record` - Skip logging (NSNumber/BOOL)
- `roadinfo` - Include road info (NSNumber/BOOL)
- `add_request` - Include request details (NSNumber/BOOL)

## Advanced Usage

### Configuration

```objc
OCOpenCageConfiguration *config = [[OCOpenCageConfiguration alloc] initWithAPIKey:@"your-api-key"];
config.timeoutInterval = 60.0;
config.defaultLanguage = @"en";
config.defaultLimit = 10;
config.userAgent = @"MyApp/1.0.0";

OCOpenCageClient *client = [[OCOpenCageClient alloc] initWithConfiguration:config];
```

### Detailed Response Analysis

```objc
[client forwardGeocodeQuery:@"Big Ben, London" limit:1 language:@"en" completion:^(OCGeocodingResponse *response, NSError *error) {
    if (response.firstResult) {
        OCGeocodingResult *result = response.firstResult;
        
        NSLog(@"Address: %@", result.formattedAddress);
        NSLog(@"Coordinates: %@", result.location);
        NSLog(@"Confidence: %ld", (long)result.confidence);
        
        // Access address components
        if (result.components) {
            NSLog(@"Country: %@", result.components.country);
            NSLog(@"City: %@", result.components.city);
            NSLog(@"Road: %@", result.components.road);
            NSLog(@"Postcode: %@", result.components.postcode);
        }
        
        NSLog(@"Total results: %ld", (long)response.totalResults);
    }
}];
```

### Batch Processing

```objc
NSArray *addresses = @[
    @"Berlin, Germany",
    @"Paris, France",
    @"London, UK"
];

[client batchForwardGeocodeAddresses:addresses
               delayBetweenRequests:0.2
                      progressBlock:^(NSUInteger completed, NSUInteger total) {
    NSLog(@"Progress: %lu/%lu", (unsigned long)completed, (unsigned long)total);
} completion:^(NSDictionary<NSString *,OCGeoPoint *> *results, NSError *error) {
    if (results) {
        for (NSString *address in results) {
            OCGeoPoint *coordinate = results[address];
            NSLog(@"%@ → %@", address, coordinate);
        }
    }
}];
```

### Static Helper Methods

```objc
// Quick operations without creating client instance
[OCOpenCageGeocoding coordinatesForAddress:@"Tokyo, Japan"
                                    apiKey:@"your-api-key"
                                completion:^(OCGeoPoint *coordinate, NSError *error) {
    // Handle result
}];

// Or set API key in Info.plist under "OCOpenCageAPIKey"
[OCOpenCageGeocoding coordinatesForAddress:@"Tokyo, Japan"
                                    apiKey:nil  // Will use Info.plist key
                                completion:^(OCGeoPoint *coordinate, NSError *error) {
    // Handle result
}];
```

## iOS Integration Examples

### UIViewController Integration

```objc
@interface ViewController ()
@property (nonatomic, strong) OCOpenCageClient *geocodingClient;
@property (weak, nonatomic) IBOutlet UITextField *addressTextField;
@property (weak, nonatomic) IBOutlet UILabel *coordinatesLabel;
@end

@implementation ViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    // Initialize geocoding client
    self.geocodingClient = [[OCOpenCageClient alloc] initWithAPIKey:@"your-api-key"];
}

- (IBAction)geocodeButtonTapped:(id)sender {
    NSString *address = self.addressTextField.text;
    if (address.length == 0) return;
    
    // Show loading state
    self.coordinatesLabel.text = @"Geocoding...";
    
    [self.geocodingClient coordinatesForAddress:address completion:^(OCGeoPoint *coordinate, NSError *error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            if (error) {
                self.coordinatesLabel.text = [NSString stringWithFormat:@"Error: %@", error.localizedDescription];
            } else if (coordinate) {
                self.coordinatesLabel.text = [NSString stringWithFormat:@"%.6f, %.6f", 
                                            coordinate.latitude, coordinate.longitude];
            } else {
                self.coordinatesLabel.text = @"No results found";
            }
        });
    }];
}

@end
```

### MapKit Integration

```objc
#import <MapKit/MapKit.h>

- (void)geocodeAndShowOnMap:(NSString *)address {
    [self.geocodingClient forwardGeocodeQuery:address completion:^(OCGeocodingResponse *response, NSError *error) {
        if (response.firstResult) {
            OCGeoPoint *location = response.firstResult.location;
            
            // Create map annotation
            MKPointAnnotation *annotation = [[MKPointAnnotation alloc] init];
            annotation.coordinate = CLLocationCoordinate2DMake(location.latitude, location.longitude);
            annotation.title = response.firstResult.formattedAddress;
            
            dispatch_async(dispatch_get_main_queue(), ^{
                [self.mapView addAnnotation:annotation];
                
                // Center map on location
                MKCoordinateRegion region = MKCoordinateRegionMakeWithDistance(
                    annotation.coordinate, 10000, 10000);
                [self.mapView setRegion:region animated:YES];
            });
        }
    }];
}
```

### Core Location Integration

```objc
#import <CoreLocation/CoreLocation.h>

- (void)reverseGeocodeCurrentLocation:(CLLocation *)location {
    [self.geocodingClient reverseGeocodeLatitude:location.coordinate.latitude
                                       longitude:location.coordinate.longitude
                                      completion:^(OCGeocodingResponse *response, NSError *error) {
        if (response.firstResult) {
            NSString *address = response.firstResult.formattedAddress;
            NSLog(@"Current address: %@", address);
            
            // Update UI on main queue
            dispatch_async(dispatch_get_main_queue(), ^{
                self.currentAddressLabel.text = address;
            });
        }
    }];
}
```

## Data Models

### OCGeoPoint

```objc
// Create a geo point
OCGeoPoint *point = [[OCGeoPoint alloc] initWithLatitude:52.520008 longitude:13.404954];
// or
OCGeoPoint *point = [OCGeoPoint geoPointWithLatitude:52.520008 longitude:13.404954];

// Use the point
NSLog(@"Coordinates: %@", [point coordinateString]); // "52.520008,13.404954"
BOOL isValid = [point isValid]; // Validate coordinate ranges

// NSSecureCoding support
NSData *data = [NSKeyedArchiver archivedDataWithRootObject:point requiringSecureCoding:YES error:nil];
OCGeoPoint *restored = [NSKeyedUnarchiver unarchivedObjectOfClass:[OCGeoPoint class] 
                                                         fromData:data error:nil];
```

### OCGeocodingResult

```objc
// Access result properties
NSString *address = result.formattedAddress;
OCGeoPoint *location = result.location;
NSInteger confidence = result.confidence; // 1-10 scale
OCAddressComponents *components = result.components;

// Address components
NSString *country = result.components.country;
NSString *city = result.components.city;
NSString *road = result.components.road;
NSString *postcode = result.components.postcode;
```

### OCGeocodingResponse

```objc
// Access response properties
NSArray<OCGeocodingResult *> *allResults = response.results;
OCGeocodingResult *firstResult = response.firstResult; // Convenience property
NSInteger totalResults = response.totalResults;

// Iterate through results
for (OCGeocodingResult *result in response.results) {
    NSLog(@"%@: %@", result.formattedAddress, result.location);
}
```

## Error Handling

The SDK provides comprehensive error handling with specific error types:

```objc
[client forwardGeocodeQuery:@"Some Address" completion:^(OCGeocodingResponse *response, NSError *error) {
    if (error) {
        switch (error.code) {
            case OCOpenCageErrorCodeInvalidAPIKey:
                NSLog(@"Invalid API key");
                break;
            case OCOpenCageErrorCodeQuotaExceeded:
                NSLog(@"API quota exceeded");
                break;
            case OCOpenCageErrorCodeRateLimitExceeded:
                NSLog(@"Rate limit exceeded - slow down requests");
                break;
            case OCOpenCageErrorCodeNetworkError:
                NSLog(@"Network error: %@", error.localizedDescription);
                break;
            case OCOpenCageErrorCodeInvalidResponse:
                NSLog(@"Invalid response from server");
                break;
            default:
                NSLog(@"Other error: %@", error.localizedDescription);
                break;
        }
    }
}];
```

## Configuration Options

### OCOpenCageConfiguration Properties

| Property | Default | Description |
|----------|---------|-------------|
| `apiKey` | Required | Your OpenCage API key |
| `baseURL` | `https://api.opencagedata.com/geocode/v1` | API base URL |
| `userAgent` | `OpenCage-ObjC-SDK/1.0.0` | HTTP User Agent |
| `timeoutInterval` | 30.0 | Request timeout in seconds |
| `defaultLanguage` | `en` | Default result language |
| `defaultLimit` | 10 | Default number of results |
| `prettyPrint` | NO | Format JSON responses |
| `noAnnotations` | YES | Exclude extra data |

### Custom Configuration Example

```objc
OCOpenCageConfiguration *config = [OCOpenCageConfiguration configurationWithAPIKey:@"your-key"];
config.timeoutInterval = 45.0;
config.defaultLanguage = @"de";
config.userAgent = @"MyApp/2.0 (iOS)";

OCOpenCageClient *client = [[OCOpenCageClient alloc] initWithConfiguration:config];
```

## Rate Limiting and Best Practices

The OpenCage API has rate limits. Follow these best practices:

### 1. Respect Rate Limits

```objc
// Use batch processing with delays
[client batchForwardGeocodeAddresses:addresses
               delayBetweenRequests:0.2  // 200ms delay = 5 req/sec max
                      progressBlock:nil
                         completion:completion];
```

### 2. Cache Results

```objc
// Cache geocoding results
@property (nonatomic, strong) NSMutableDictionary *geocodingCache;

- (void)geocodeWithCaching:(NSString *)address completion:(OCCoordinateCompletionBlock)completion {
    // Check cache first
    OCGeoPoint *cached = self.geocodingCache[address];
    if (cached) {
        completion(cached, nil);
        return;
    }
    
    // Geocode and cache result
    [self.geocodingClient coordinatesForAddress:address completion:^(OCGeoPoint *coordinate, NSError *error) {
        if (coordinate) {
            self.geocodingCache[address] = coordinate;
        }
        completion(coordinate, error);
    }];
}
```

### 3. Handle Errors Gracefully

```objc
- (void)geocodeWithRetry:(NSString *)address completion:(OCCoordinateCompletionBlock)completion {
    [self.geocodingClient coordinatesForAddress:address completion:^(OCGeoPoint *coordinate, NSError *error) {
        if (error && error.code == OCOpenCageErrorCodeRateLimitExceeded) {
            // Wait and retry
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                [self geocodeWithRetry:address completion:completion];
            });
        } else {
            completion(coordinate, error);
        }
    }];
}
```

### 4. Monitor Usage

Monitor your API usage in the [OpenCage Dashboard](https://opencagedata.com/dashboard).

## Threading

The SDK is thread-safe and handles threading appropriately:

- **Network requests**: Performed on background queues
- **Completion blocks**: Called on the main queue (UI-safe)
- **Batch operations**: Use background processing with main queue callbacks

```objc
// All completion blocks are called on main queue - safe for UI updates
[client coordinatesForAddress:address completion:^(OCGeoPoint *coordinate, NSError *error) {
    // This runs on main queue - safe to update UI
    self.label.text = coordinate.coordinateString;
}];
```

## Testing

### Unit Tests

The SDK includes comprehensive unit tests. Run with Xcode or:

```bash
xcodebuild test -workspace OpenCageGeocoding.xcworkspace -scheme OpenCageGeocoding-iOS
```

### Integration with Test Frameworks

```objc
// OCMock example
OCOpenCageClient *mockClient = OCMockObject.niceMockForClass(OCOpenCageClient.class);
OCMStub([mockClient coordinatesForAddress:@"Test" completion:[OCMArg any]])
    .andDo(^(NSInvocation *invocation) {
        OCCoordinateCompletionBlock completion;
        [invocation getArgument:&completion atIndex:3];
        completion([OCGeoPoint geoPointWithLatitude:1.0 longitude:2.0], nil);
    });
```

## Migration Guide

### From REST API

```objc
// Instead of manual URL requests:
// GET https://api.opencagedata.com/geocode/v1/json?q=Berlin&key=YOUR_KEY

// Use the SDK:
[client coordinatesForAddress:@"Berlin" completion:^(OCGeoPoint *coordinate, NSError *error) {
    // Handle result
}];
```

### From Other Geocoding SDKs

The OpenCage SDK uses familiar patterns:

```objc
// Similar to CLGeocoder
[client forwardGeocodeQuery:query completion:^(OCGeocodingResponse *response, NSError *error) {
    // Handle response similar to CLPlacemark array
}];
```

## Examples

The repository includes comprehensive examples demonstrating:

- Basic forward and reverse geocoding
- Batch processing with progress tracking
- Error handling patterns
- iOS app integration
- MapKit integration
- Core Location integration
- Configuration options

Run the example project:

```bash
cd Examples
open OpenCageExamples.xcodeproj
```

## Support

- 📖 [OpenCage API Documentation](https://opencagedata.com/api)
- 💬 [OpenCage Support](https://opencagedata.com/contact)  
- 🐛 [Report Issues](https://github.com/opencagedata/opencage-objc-sdk/issues)
- 💡 [Feature Requests](https://github.com/opencagedata/opencage-objc-sdk/discussions)
- 📱 [iOS Developer Guide](https://opencagedata.com/tutorials/geocode-in-ios-app)

## Contributing

1. Fork the repository
2. Create a feature branch
3. Add tests for new functionality  
4. Ensure all tests pass
5. Update documentation
6. Submit a pull request

## Requirements

- Xcode 12.0+
- iOS 11.0+ / macOS 10.13+ / tvOS 11.0+ / watchOS 4.0+
- ARC (Automatic Reference Counting)

## License

MIT License

Copyright (c) 2025 Rome Stone

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.

## Changelog

See [CHANGELOG.md](CHANGELOG.md) for version history and changes.

---

Author: Rome Stone