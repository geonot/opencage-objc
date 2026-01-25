//
//  OpenCageGeocoding.h
//  OpenCage Geocoding API - Objective-C SDK
//
//  A comprehensive Objective-C SDK for the OpenCage Geocoding API.
//  Provides forward geocoding, reverse geocoding, and utility functions
//  with proper Foundation patterns and block-based callbacks.
//
//  Author: Rome Stone
//  Copyright: Copyright (c) 2025 Rome Stone
//  License: MIT
//  Version: 1.0.0
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

// Forward declarations
@class OCGeocodingResult;
@class OCGeocodingResponse;
@class OCGeoPoint;
@class OCAddressComponents;

#pragma mark - Constants

/// OpenCage SDK version
extern NSString * const OCOpenCageSDKVersion;

/// Default API base URL
extern NSString * const OCOpenCageAPIBaseURL;

/// Default timeout interval
extern NSTimeInterval const OCDefaultTimeoutInterval;

/// User Agent string
extern NSString * const OCDefaultUserAgent;

#pragma mark - Error Domain and Codes

/// OpenCage error domain
extern NSString * const OCOpenCageErrorDomain;

/// OpenCage error codes
typedef NS_ENUM(NSInteger, OCOpenCageErrorCode) {
    OCOpenCageErrorCodeUnknown = 0,
    OCOpenCageErrorCodeInvalidAPIKey = 401,
    OCOpenCageErrorCodeQuotaExceeded = 402,
    OCOpenCageErrorCodeAccessDenied = 403,
    OCOpenCageErrorCodeRateLimitExceeded = 429,
    OCOpenCageErrorCodeServerError = 500,
    OCOpenCageErrorCodeNetworkError = 1000,
    OCOpenCageErrorCodeInvalidResponse = 1001,
    OCOpenCageErrorCodeInvalidParameters = 1002
};

#pragma mark - Block Definitions

/// Completion block for geocoding operations
typedef void (^OCGeocodingCompletionBlock)(OCGeocodingResponse * _Nullable response, NSError * _Nullable error);

/// Completion block for coordinate operations
typedef void (^OCCoordinateCompletionBlock)(OCGeoPoint * _Nullable coordinate, NSError * _Nullable error);

/// Completion block for address operations  
typedef void (^OCAddressCompletionBlock)(NSString * _Nullable address, NSError * _Nullable error);

/// Completion block for connectivity test
typedef void (^OCConnectivityCompletionBlock)(BOOL isReachable, NSError * _Nullable error);

/// Progress block for batch operations
typedef void (^OCBatchProgressBlock)(NSUInteger completed, NSUInteger total);

/// Completion block for batch operations
typedef void (^OCBatchCompletionBlock)(NSDictionary<NSString *, OCGeoPoint *> * _Nullable results, NSError * _Nullable error);

#pragma mark - Data Models

/**
 * Represents a geographic point with latitude and longitude
 */
@interface OCGeoPoint : NSObject <NSCopying, NSSecureCoding>

/// Latitude in degrees (-90 to 90)
@property (nonatomic, assign) double latitude;

/// Longitude in degrees (-180 to 180)
@property (nonatomic, assign) double longitude;

/**
 * Initialize with latitude and longitude
 * @param latitude Latitude in degrees
 * @param longitude Longitude in degrees
 * @return Initialized OCGeoPoint instance
 */
- (instancetype)initWithLatitude:(double)latitude longitude:(double)longitude;

/**
 * Create autoreleased instance with coordinates
 * @param latitude Latitude in degrees
 * @param longitude Longitude in degrees
 * @return Autoreleased OCGeoPoint instance
 */
+ (instancetype)geoPointWithLatitude:(double)latitude longitude:(double)longitude;

/**
 * String representation of coordinates in "latitude,longitude" format
 * @return Formatted coordinate string
 */
- (NSString *)coordinateString;

/**
 * Validate coordinate values
 * @return YES if coordinates are valid, NO otherwise
 */
- (BOOL)isValid;

@end

/**
 * Represents address components from geocoding results
 */
@interface OCAddressComponents : NSObject

@property (nonatomic, copy, nullable) NSString *city;
@property (nonatomic, copy, nullable) NSString *country;
@property (nonatomic, copy, nullable) NSString *countryCode;
@property (nonatomic, copy, nullable) NSString *postcode;
@property (nonatomic, copy, nullable) NSString *road;
@property (nonatomic, copy, nullable) NSString *state;
@property (nonatomic, copy, nullable) NSString *suburb;
@property (nonatomic, copy, nullable) NSString *houseNumber;

/**
 * Initialize from dictionary (typically from API response)
 * @param dictionary Dictionary containing address components
 * @return Initialized OCAddressComponents instance
 */
- (instancetype)initWithDictionary:(NSDictionary *)dictionary;

@end

/**
 * Represents a single geocoding result
 */
@interface OCGeocodingResult : NSObject

/// Formatted address string
@property (nonatomic, copy, nullable) NSString *formattedAddress;

/// Geographic coordinates
@property (nonatomic, strong, nullable) OCGeoPoint *location;

/// Address components
@property (nonatomic, strong, nullable) OCAddressComponents *components;

/// Confidence level (1-10)
@property (nonatomic, assign) NSInteger confidence;

/// Bounding box information (optional)
@property (nonatomic, strong, nullable) NSDictionary *bounds;

/**
 * Initialize from dictionary (typically from API response)
 * @param dictionary Dictionary containing result data
 * @return Initialized OCGeocodingResult instance
 */
- (instancetype)initWithDictionary:(NSDictionary *)dictionary;

@end

/**
 * Represents the complete API response
 */
@interface OCGeocodingResponse : NSObject

/// Array of geocoding results
@property (nonatomic, strong) NSArray<OCGeocodingResult *> *results;

/// Status information
@property (nonatomic, strong, nullable) NSDictionary *status;

/// Total number of results
@property (nonatomic, assign) NSInteger totalResults;

/// First result (convenience property)
@property (nonatomic, strong, nullable, readonly) OCGeocodingResult *firstResult;

/**
 * Initialize from dictionary (typically from API response)
 * @param dictionary Dictionary containing response data
 * @return Initialized OCGeocodingResponse instance
 */
- (instancetype)initWithDictionary:(NSDictionary *)dictionary;

@end

#pragma mark - Configuration

/**
 * Configuration object for OpenCage client
 */
@interface OCOpenCageConfiguration : NSObject <NSCopying>

/// API key (required)
@property (nonatomic, copy) NSString *apiKey;

/// API base URL
@property (nonatomic, copy) NSString *baseURL;

/// User agent string
@property (nonatomic, copy) NSString *userAgent;

/// Request timeout interval
@property (nonatomic, assign) NSTimeInterval timeoutInterval;

/// Default language for results
@property (nonatomic, copy) NSString *defaultLanguage;

/// Default maximum number of results
@property (nonatomic, assign) NSInteger defaultLimit;

/// Whether to request pretty-printed JSON
@property (nonatomic, assign) BOOL prettyPrint;

/// Whether to exclude annotations from response
@property (nonatomic, assign) BOOL noAnnotations;

/**
 * Initialize with API key
 * @param apiKey Your OpenCage API key
 * @return Initialized configuration instance
 */
- (instancetype)initWithAPIKey:(NSString *)apiKey;

/**
 * Create default configuration with API key
 * @param apiKey Your OpenCage API key
 * @return Autoreleased configuration instance
 */
+ (instancetype)configurationWithAPIKey:(NSString *)apiKey;

/**
 * Validate configuration parameters
 * @param error Pointer to error object (optional)
 * @return YES if configuration is valid, NO otherwise
 */
- (BOOL)isValidWithError:(NSError **)error;

@end

#pragma mark - Main Client

/**
 * Main client class for the OpenCage Geocoding API
 */
@interface OCOpenCageClient : NSObject

/// Client configuration
@property (nonatomic, strong, readonly) OCOpenCageConfiguration *configuration;

/// URL session for network requests
@property (nonatomic, strong, readonly) NSURLSession *URLSession;

#pragma mark - Initialization

/**
 * Initialize with API key
 * @param apiKey Your OpenCage API key
 * @return Initialized client instance
 */
- (instancetype)initWithAPIKey:(NSString *)apiKey;

/**
 * Initialize with configuration
 * @param configuration Client configuration
 * @return Initialized client instance
 */
- (instancetype)initWithConfiguration:(OCOpenCageConfiguration *)configuration;

/**
 * Initialize with configuration and custom URL session
 * @param configuration Client configuration
 * @param URLSession Custom URL session
 * @return Initialized client instance
 */
- (instancetype)initWithConfiguration:(OCOpenCageConfiguration *)configuration
                           URLSession:(NSURLSession *)URLSession NS_DESIGNATED_INITIALIZER;

#pragma mark - Core API Methods

/**
 * Perform forward geocoding (address to coordinates)
 * @param query Address or place name to geocode
 * @param completion Completion block called with results or error
 */
- (void)forwardGeocodeQuery:(NSString *)query
                 completion:(OCGeocodingCompletionBlock)completion;

/**
 * Perform forward geocoding with options
 * @param query Address or place name to geocode
 * @param limit Maximum number of results (optional, uses default if 0)
 * @param language Language for results (optional, uses default if nil)
 * @param completion Completion block called with results or error
 */
- (void)forwardGeocodeQuery:(NSString *)query
                      limit:(NSInteger)limit
                   language:(nullable NSString *)language
                 completion:(OCGeocodingCompletionBlock)completion;

/**
 * Perform reverse geocoding (coordinates to address)
 * @param latitude Latitude coordinate
 * @param longitude Longitude coordinate
 * @param completion Completion block called with results or error
 */
- (void)reverseGeocodeLatitude:(double)latitude
                     longitude:(double)longitude
                    completion:(OCGeocodingCompletionBlock)completion;

/**
 * Perform reverse geocoding with options
 * @param latitude Latitude coordinate
 * @param longitude Longitude coordinate
 * @param language Language for results (optional, uses default if nil)
 * @param completion Completion block called with results or error
 */
- (void)reverseGeocodeLatitude:(double)latitude
                     longitude:(double)longitude
                      language:(nullable NSString *)language
                    completion:(OCGeocodingCompletionBlock)completion;

/**
 * Perform reverse geocoding using OCGeoPoint
 * @param geoPoint Geographic point to reverse geocode
 * @param completion Completion block called with results or error
 */
- (void)reverseGeocodeGeoPoint:(OCGeoPoint *)geoPoint
                    completion:(OCGeocodingCompletionBlock)completion;

/**
 * Perform reverse geocoding using OCGeoPoint with options
 * @param geoPoint Geographic point to reverse geocode
 * @param language Language for results (optional, uses default if nil)
 * @param completion Completion block called with results or error
 */
- (void)reverseGeocodeGeoPoint:(OCGeoPoint *)geoPoint
                      language:(nullable NSString *)language
                    completion:(OCGeocodingCompletionBlock)completion;

#pragma mark - Advanced Geocoding Methods

/**
 * Perform advanced forward geocoding with comprehensive parameter support
 * @param query Address or place name to geocode
 * @param options Dictionary of advanced options (countrycode, bounds, proximity, abbrv, etc.)
 * @param completion Completion block called with results or error
 */
- (void)forwardGeocodeAdvanced:(NSString *)query
                       options:(nullable NSDictionary<NSString *, id> *)options
                    completion:(OCGeocodingCompletionBlock)completion;

/**
 * Perform advanced reverse geocoding with comprehensive parameter support
 * @param latitude Latitude coordinate
 * @param longitude Longitude coordinate
 * @param options Dictionary of advanced options (abbrv, roadinfo, etc.)
 * @param completion Completion block called with results or error
 */
- (void)reverseGeocodeAdvanced:(double)latitude
                     longitude:(double)longitude
                       options:(nullable NSDictionary<NSString *, id> *)options
                    completion:(OCGeocodingCompletionBlock)completion;

/**
 * Perform advanced reverse geocoding using OCGeoPoint with comprehensive parameter support
 * @param geoPoint Geographic point to reverse geocode
 * @param options Dictionary of advanced options (abbrv, roadinfo, etc.)
 * @param completion Completion block called with results or error
 */
- (void)reverseGeocodeAdvancedGeoPoint:(OCGeoPoint *)geoPoint
                               options:(nullable NSDictionary<NSString *, id> *)options
                            completion:(OCGeocodingCompletionBlock)completion;

#pragma mark - Convenience Methods

/**
 * Get coordinates for an address
 * @param address Address to geocode
 * @param completion Completion block called with coordinates or error
 */
- (void)coordinatesForAddress:(NSString *)address
                   completion:(OCCoordinateCompletionBlock)completion;

/**
 * Get address for coordinates
 * @param latitude Latitude coordinate
 * @param longitude Longitude coordinate
 * @param completion Completion block called with address or error
 */
- (void)addressForLatitude:(double)latitude
                 longitude:(double)longitude
                completion:(OCAddressCompletionBlock)completion;

/**
 * Get address for OCGeoPoint
 * @param geoPoint Geographic point
 * @param completion Completion block called with address or error
 */
- (void)addressForGeoPoint:(OCGeoPoint *)geoPoint
                completion:(OCAddressCompletionBlock)completion;

/**
 * Test connectivity to OpenCage API
 * @param completion Completion block called with connectivity result
 */
- (void)testConnectivityWithCompletion:(OCConnectivityCompletionBlock)completion;

#pragma mark - Batch Operations

/**
 * Batch forward geocoding with progress tracking
 * @param addresses Array of address strings to geocode
 * @param delayBetweenRequests Delay between requests (for rate limiting)
 * @param progressBlock Progress block called for each completed request (optional)
 * @param completion Completion block called with results dictionary
 */
- (void)batchForwardGeocodeAddresses:(NSArray<NSString *> *)addresses
               delayBetweenRequests:(NSTimeInterval)delayBetweenRequests
                      progressBlock:(nullable OCBatchProgressBlock)progressBlock
                         completion:(OCBatchCompletionBlock)completion;

/**
 * Batch reverse geocoding with progress tracking
 * @param geoPoints Array of OCGeoPoint objects to reverse geocode
 * @param delayBetweenRequests Delay between requests (for rate limiting)
 * @param progressBlock Progress block called for each completed request (optional)
 * @param completion Completion block called with results dictionary
 */
- (void)batchReverseGeocodeGeoPoints:(NSArray<OCGeoPoint *> *)geoPoints
               delayBetweenRequests:(NSTimeInterval)delayBetweenRequests
                      progressBlock:(nullable OCBatchProgressBlock)progressBlock
                         completion:(void (^)(NSDictionary<OCGeoPoint *, NSString *> * _Nullable results, NSError * _Nullable error))completion;

#pragma mark - Request Management

/**
 * Cancel all pending requests
 */
- (void)cancelAllRequests;

@end

#pragma mark - Static Helper Methods

/**
 * Static helper class for quick geocoding operations
 */
@interface OCOpenCageGeocoding : NSObject

/**
 * Quick forward geocoding using API key from Info.plist or parameter
 * @param address Address to geocode
 * @param apiKey API key (optional if set in Info.plist under OCOpenCageAPIKey)
 * @param completion Completion block with coordinates or error
 */
+ (void)coordinatesForAddress:(NSString *)address
                       apiKey:(nullable NSString *)apiKey
                   completion:(OCCoordinateCompletionBlock)completion;

/**
 * Quick reverse geocoding using API key from Info.plist or parameter
 * @param latitude Latitude coordinate
 * @param longitude Longitude coordinate
 * @param apiKey API key (optional if set in Info.plist under OCOpenCageAPIKey)
 * @param completion Completion block with address or error
 */
+ (void)addressForLatitude:(double)latitude
                 longitude:(double)longitude
                    apiKey:(nullable NSString *)apiKey
                completion:(OCAddressCompletionBlock)completion;

/**
 * Test API connectivity
 * @param completion Completion block with connectivity result
 */
+ (void)testConnectivityWithCompletion:(OCConnectivityCompletionBlock)completion;

@end

#pragma mark - Utility Functions

/**
 * Create NSError with OpenCage error domain and code
 * @param code Error code
 * @param description Error description
 * @return NSError instance
 */
extern NSError * OCCreateError(OCOpenCageErrorCode code, NSString *description);

/**
 * Create NSError with OpenCage error domain, code and underlying error
 * @param code Error code
 * @param description Error description
 * @param underlyingError Underlying error
 * @return NSError instance
 */
extern NSError * OCCreateErrorWithUnderlyingError(OCOpenCageErrorCode code, NSString *description, NSError *underlyingError);

/**
 * Validate coordinate values
 * @param latitude Latitude to validate
 * @param longitude Longitude to validate
 * @return YES if coordinates are valid, NO otherwise
 */
extern BOOL OCValidateCoordinates(double latitude, double longitude);

NS_ASSUME_NONNULL_END