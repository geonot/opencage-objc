//
//  OpenCageGeocoding.m
//  OpenCage Geocoding API - Objective-C SDK
//
//  Implementation of the OpenCage Geocoding API Objective-C SDK
//
//  Author: Rome Stone
//  Copyright: Copyright (c) 2025 Rome Stone
//  License: MIT  
//  Version: 1.0.0
//

#import "OpenCageGeocoding.h"

#pragma mark - Constants

NSString * const OCOpenCageSDKVersion = @"1.0.0";
NSString * const OCOpenCageAPIBaseURL = @"https://api.opencagedata.com/geocode/v1";
NSTimeInterval const OCDefaultTimeoutInterval = 30.0;
NSString * const OCDefaultUserAgent = @"OpenCage-ObjC-SDK/1.0.0 (Rome Stone)";
NSString * const OCOpenCageErrorDomain = @"com.opencagedata.sdk.error";

#pragma mark - Utility Functions

NSError * OCCreateError(OCOpenCageErrorCode code, NSString *description) {
    return [NSError errorWithDomain:OCOpenCageErrorDomain
                               code:code
                           userInfo:@{NSLocalizedDescriptionKey: description}];
}

NSError * OCCreateErrorWithUnderlyingError(OCOpenCageErrorCode code, NSString *description, NSError *underlyingError) {
    NSMutableDictionary *userInfo = [@{NSLocalizedDescriptionKey: description} mutableCopy];
    if (underlyingError) {
        userInfo[NSUnderlyingErrorKey] = underlyingError;
    }
    return [NSError errorWithDomain:OCOpenCageErrorDomain
                               code:code
                           userInfo:[userInfo copy]];
}

BOOL OCValidateCoordinates(double latitude, double longitude) {
    return (latitude >= -90.0 && latitude <= 90.0) &&
           (longitude >= -180.0 && longitude <= 180.0);
}

#pragma mark - OCGeoPoint Implementation

@implementation OCGeoPoint

#pragma mark - Initialization

- (instancetype)initWithLatitude:(double)latitude longitude:(double)longitude {
    if (self = [super init]) {
        _latitude = latitude;
        _longitude = longitude;
    }
    return self;
}

+ (instancetype)geoPointWithLatitude:(double)latitude longitude:(double)longitude {
    return [[self alloc] initWithLatitude:latitude longitude:longitude];
}

#pragma mark - Public Methods

- (NSString *)coordinateString {
    return [NSString stringWithFormat:@"%.6f,%.6f", self.latitude, self.longitude];
}

- (BOOL)isValid {
    return OCValidateCoordinates(self.latitude, self.longitude);
}

#pragma mark - NSObject Overrides

- (NSString *)description {
    return [NSString stringWithFormat:@"<OCGeoPoint: %p> lat=%.6f, lng=%.6f", 
            self, self.latitude, self.longitude];
}

- (BOOL)isEqual:(id)object {
    if (self == object) return YES;
    if (![object isKindOfClass:[OCGeoPoint class]]) return NO;
    
    OCGeoPoint *other = (OCGeoPoint *)object;
    return fabs(self.latitude - other.latitude) < 0.000001 &&
           fabs(self.longitude - other.longitude) < 0.000001;
}

- (NSUInteger)hash {
    return [@(self.latitude) hash] ^ [@(self.longitude) hash];
}

#pragma mark - NSCopying

- (id)copyWithZone:(NSZone *)zone {
    return [[OCGeoPoint alloc] initWithLatitude:self.latitude longitude:self.longitude];
}

#pragma mark - NSSecureCoding

+ (BOOL)supportsSecureCoding {
    return YES;
}

- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeDouble:self.latitude forKey:@"latitude"];
    [coder encodeDouble:self.longitude forKey:@"longitude"];
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    double latitude = [coder decodeDoubleForKey:@"latitude"];
    double longitude = [coder decodeDoubleForKey:@"longitude"];
    return [self initWithLatitude:latitude longitude:longitude];
}

@end

#pragma mark - OCAddressComponents Implementation

@implementation OCAddressComponents

- (instancetype)initWithDictionary:(NSDictionary *)dictionary {
    if (self = [super init]) {
        _city = [dictionary[@"city"] copy];
        _country = [dictionary[@"country"] copy];
        _countryCode = [dictionary[@"country_code"] copy];
        _postcode = [dictionary[@"postcode"] copy];
        _road = [dictionary[@"road"] copy];
        _state = [dictionary[@"state"] copy];
        _suburb = [dictionary[@"suburb"] copy];
        _houseNumber = [dictionary[@"house_number"] copy];
    }
    return self;
}

- (NSString *)description {
    return [NSString stringWithFormat:@"<OCAddressComponents: %p> country=%@, city=%@, road=%@", 
            self, self.country, self.city, self.road];
}

@end

#pragma mark - OCGeocodingResult Implementation

@implementation OCGeocodingResult

- (instancetype)initWithDictionary:(NSDictionary *)dictionary {
    if (self = [super init]) {
        _formattedAddress = [dictionary[@"formatted"] copy];
        _confidence = [dictionary[@"confidence"] integerValue];
        _bounds = [dictionary[@"bounds"] copy];
        
        // Parse geometry
        NSDictionary *geometry = dictionary[@"geometry"];
        if (geometry && [geometry isKindOfClass:[NSDictionary class]]) {
            NSNumber *lat = geometry[@"lat"];
            NSNumber *lng = geometry[@"lng"];
            if (lat && lng) {
                _location = [[OCGeoPoint alloc] initWithLatitude:[lat doubleValue] 
                                                       longitude:[lng doubleValue]];
            }
        }
        
        // Parse components
        NSDictionary *components = dictionary[@"components"];
        if (components && [components isKindOfClass:[NSDictionary class]]) {
            _components = [[OCAddressComponents alloc] initWithDictionary:components];
        }
    }
    return self;
}

- (NSString *)description {
    return [NSString stringWithFormat:@"<OCGeocodingResult: %p> %@ (%@)", 
            self, self.formattedAddress, self.location];
}

@end

#pragma mark - OCGeocodingResponse Implementation

@implementation OCGeocodingResponse

- (instancetype)initWithDictionary:(NSDictionary *)dictionary {
    if (self = [super init]) {
        _status = [dictionary[@"status"] copy];
        _totalResults = [dictionary[@"total_results"] integerValue];
        
        // Parse results array
        NSArray *resultsArray = dictionary[@"results"];
        if (resultsArray && [resultsArray isKindOfClass:[NSArray class]]) {
            NSMutableArray *results = [[NSMutableArray alloc] initWithCapacity:resultsArray.count];
            for (NSDictionary *resultDict in resultsArray) {
                if ([resultDict isKindOfClass:[NSDictionary class]]) {
                    OCGeocodingResult *result = [[OCGeocodingResult alloc] initWithDictionary:resultDict];
                    [results addObject:result];
                }
            }
            _results = [results copy];
        } else {
            _results = @[];
        }
    }
    return self;
}

- (OCGeocodingResult *)firstResult {
    return self.results.count > 0 ? self.results.firstObject : nil;
}

- (NSString *)description {
    return [NSString stringWithFormat:@"<OCGeocodingResponse: %p> %lu results", 
            self, (unsigned long)self.results.count];
}

@end

#pragma mark - OCOpenCageConfiguration Implementation

@implementation OCOpenCageConfiguration

- (instancetype)init {
    if (self = [super init]) {
        _baseURL = OCOpenCageAPIBaseURL;
        _userAgent = OCDefaultUserAgent;
        _timeoutInterval = OCDefaultTimeoutInterval;
        _defaultLanguage = @"en";
        _defaultLimit = 10;
        _prettyPrint = NO;
        _noAnnotations = YES;
    }
    return self;
}

- (instancetype)initWithAPIKey:(NSString *)apiKey {
    if (self = [self init]) {
        _apiKey = [apiKey copy];
    }
    return self;
}

+ (instancetype)configurationWithAPIKey:(NSString *)apiKey {
    return [[self alloc] initWithAPIKey:apiKey];
}

- (BOOL)isValidWithError:(NSError **)error {
    if (!self.apiKey || self.apiKey.length == 0) {
        if (error) {
            *error = OCCreateError(OCOpenCageErrorCodeInvalidParameters, @"API key is required");
        }
        return NO;
    }
    
    if (self.timeoutInterval <= 0) {
        if (error) {
            *error = OCCreateError(OCOpenCageErrorCodeInvalidParameters, @"Timeout interval must be positive");
        }
        return NO;
    }
    
    return YES;
}

#pragma mark - NSCopying

- (id)copyWithZone:(NSZone *)zone {
    OCOpenCageConfiguration *copy = [[OCOpenCageConfiguration alloc] init];
    copy.apiKey = self.apiKey;
    copy.baseURL = self.baseURL;
    copy.userAgent = self.userAgent;
    copy.timeoutInterval = self.timeoutInterval;
    copy.defaultLanguage = self.defaultLanguage;
    copy.defaultLimit = self.defaultLimit;
    copy.prettyPrint = self.prettyPrint;
    copy.noAnnotations = self.noAnnotations;
    return copy;
}

@end

#pragma mark - OCOpenCageClient Implementation

@implementation OCOpenCageClient

#pragma mark - Initialization

- (instancetype)init {
    @throw [NSException exceptionWithName:NSInternalInconsistencyException
                                   reason:@"Use designated initializer -initWithConfiguration:URLSession:"
                                 userInfo:nil];
}

- (instancetype)initWithAPIKey:(NSString *)apiKey {
    OCOpenCageConfiguration *config = [[OCOpenCageConfiguration alloc] initWithAPIKey:apiKey];
    return [self initWithConfiguration:config];
}

- (instancetype)initWithConfiguration:(OCOpenCageConfiguration *)configuration {
    NSURLSessionConfiguration *sessionConfig = [NSURLSessionConfiguration defaultSessionConfiguration];
    sessionConfig.timeoutIntervalForRequest = configuration.timeoutInterval;
    sessionConfig.HTTPAdditionalHeaders = @{@"User-Agent": configuration.userAgent};
    
    NSURLSession *session = [NSURLSession sessionWithConfiguration:sessionConfig];
    return [self initWithConfiguration:configuration URLSession:session];
}

- (instancetype)initWithConfiguration:(OCOpenCageConfiguration *)configuration
                           URLSession:(NSURLSession *)URLSession {
    if (self = [super init]) {
        NSError *validationError;
        if (![configuration isValidWithError:&validationError]) {
            @throw [NSException exceptionWithName:NSInvalidArgumentException
                                           reason:validationError.localizedDescription
                                         userInfo:nil];
        }
        
        _configuration = [configuration copy];
        _URLSession = URLSession;
    }
    return self;
}

#pragma mark - Core API Methods

- (void)forwardGeocodeQuery:(NSString *)query
                 completion:(OCGeocodingCompletionBlock)completion {
    [self forwardGeocodeQuery:query
                        limit:0
                     language:nil
                   completion:completion];
}

- (void)forwardGeocodeQuery:(NSString *)query
                      limit:(NSInteger)limit
                   language:(NSString *)language
                 completion:(OCGeocodingCompletionBlock)completion {
    
    if (!query || query.length == 0) {
        dispatch_async(dispatch_get_main_queue(), ^{
            NSError *error = OCCreateError(OCOpenCageErrorCodeInvalidParameters, @"Query cannot be empty");
            completion(nil, error);
        });
        return;
    }
    
    NSMutableDictionary *parameters = [@{
        @"q": query,
        @"key": self.configuration.apiKey,
        @"limit": @(limit > 0 ? limit : self.configuration.defaultLimit),
        @"language": language ?: self.configuration.defaultLanguage,
        @"pretty": self.configuration.prettyPrint ? @"1" : @"0",
        @"no_annotations": self.configuration.noAnnotations ? @"1" : @"0"
    } mutableCopy];
    
    [self makeRequestWithParameters:parameters completion:completion];
}

- (void)reverseGeocodeLatitude:(double)latitude
                     longitude:(double)longitude
                    completion:(OCGeocodingCompletionBlock)completion {
    [self reverseGeocodeLatitude:latitude
                       longitude:longitude
                        language:nil
                      completion:completion];
}

- (void)reverseGeocodeLatitude:(double)latitude
                     longitude:(double)longitude
                      language:(NSString *)language
                    completion:(OCGeocodingCompletionBlock)completion {
    
    if (!OCValidateCoordinates(latitude, longitude)) {
        dispatch_async(dispatch_get_main_queue(), ^{
            NSError *error = OCCreateError(OCOpenCageErrorCodeInvalidParameters, 
                                         @"Invalid coordinates: latitude must be [-90,90], longitude must be [-180,180]");
            completion(nil, error);
        });
        return;
    }
    
    NSString *query = [NSString stringWithFormat:@"%.6f,%.6f", latitude, longitude];
    NSMutableDictionary *parameters = [@{
        @"q": query,
        @"key": self.configuration.apiKey,
        @"language": language ?: self.configuration.defaultLanguage,
        @"pretty": self.configuration.prettyPrint ? @"1" : @"0",
        @"no_annotations": self.configuration.noAnnotations ? @"1" : @"0"
    } mutableCopy];
    
    [self makeRequestWithParameters:parameters completion:completion];
}

- (void)reverseGeocodeGeoPoint:(OCGeoPoint *)geoPoint
                    completion:(OCGeocodingCompletionBlock)completion {
    [self reverseGeocodeGeoPoint:geoPoint language:nil completion:completion];
}

- (void)reverseGeocodeGeoPoint:(OCGeoPoint *)geoPoint
                      language:(NSString *)language
                    completion:(OCGeocodingCompletionBlock)completion {
    
    if (!geoPoint) {
        dispatch_async(dispatch_get_main_queue(), ^{
            NSError *error = OCCreateError(OCOpenCageErrorCodeInvalidParameters, @"GeoPoint cannot be nil");
            completion(nil, error);
        });
        return;
    }
    
    [self reverseGeocodeLatitude:geoPoint.latitude
                       longitude:geoPoint.longitude
                        language:language
                      completion:completion];
}

#pragma mark - Advanced Geocoding Methods

- (void)forwardGeocodeAdvanced:(NSString *)query
                       options:(NSDictionary<NSString *, id> *)options
                    completion:(OCGeocodingCompletionBlock)completion {
    
    if (!query || query.length == 0) {
        dispatch_async(dispatch_get_main_queue(), ^{
            NSError *error = OCCreateError(OCOpenCageErrorCodeInvalidParameters, @"Query cannot be empty");
            completion(nil, error);
        });
        return;
    }
    
    NSMutableDictionary *parameters = [@{
        @"q": query,
        @"key": self.configuration.apiKey,
        @"limit": @(self.configuration.defaultLimit),
        @"language": self.configuration.defaultLanguage ?: @"en",
        @"pretty": self.configuration.prettyPrint ? @"1" : @"0",
        @"no_annotations": self.configuration.noAnnotations ? @"1" : @"0"
    } mutableCopy];
    
    // Add advanced parameters from options dictionary
    if (options) {
        for (NSString *key in options) {
            id value = options[key];
            
            // Convert boolean values to strings
            if ([value isKindOfClass:[NSNumber class]]) {
                NSNumber *numberValue = (NSNumber *)value;
                if (strcmp([numberValue objCType], @encode(BOOL)) == 0) {
                    parameters[key] = [numberValue boolValue] ? @"1" : @"0";
                } else {
                    parameters[key] = [numberValue stringValue];
                }
            } else if ([value isKindOfClass:[NSString class]]) {
                parameters[key] = value;
            } else if ([value isKindOfClass:[NSArray class]]) {
                // Handle arrays (e.g., countrycode with multiple values)
                NSArray *arrayValue = (NSArray *)value;
                parameters[key] = [arrayValue componentsJoinedByString:@","];
            }
        }
    }
    
    [self makeRequestWithParameters:parameters completion:completion];
}

- (void)reverseGeocodeAdvanced:(double)latitude
                     longitude:(double)longitude
                       options:(NSDictionary<NSString *, id> *)options
                    completion:(OCGeocodingCompletionBlock)completion {
    
    // Validate coordinates
    if (latitude < -90.0 || latitude > 90.0) {
        dispatch_async(dispatch_get_main_queue(), ^{
            NSError *error = OCCreateError(OCOpenCageErrorCodeInvalidParameters, @"Latitude must be between -90 and 90");
            completion(nil, error);
        });
        return;
    }
    
    if (longitude < -180.0 || longitude > 180.0) {
        dispatch_async(dispatch_get_main_queue(), ^{
            NSError *error = OCCreateError(OCOpenCageErrorCodeInvalidParameters, @"Longitude must be between -180 and 180");
            completion(nil, error);
        });
        return;
    }
    
    NSString *query = [NSString stringWithFormat:@"%.6f,%.6f", latitude, longitude];
    NSMutableDictionary *parameters = [@{
        @"q": query,
        @"key": self.configuration.apiKey,
        @"language": self.configuration.defaultLanguage ?: @"en",
        @"pretty": self.configuration.prettyPrint ? @"1" : @"0",
        @"no_annotations": self.configuration.noAnnotations ? @"1" : @"0"
    } mutableCopy];
    
    // Add advanced parameters from options dictionary
    if (options) {
        for (NSString *key in options) {
            id value = options[key];
            
            // Convert boolean values to strings
            if ([value isKindOfClass:[NSNumber class]]) {
                NSNumber *numberValue = (NSNumber *)value;
                if (strcmp([numberValue objCType], @encode(BOOL)) == 0) {
                    parameters[key] = [numberValue boolValue] ? @"1" : @"0";
                } else {
                    parameters[key] = [numberValue stringValue];
                }
            } else if ([value isKindOfClass:[NSString class]]) {
                parameters[key] = value;
            }
        }
    }
    
    [self makeRequestWithParameters:parameters completion:completion];
}

- (void)reverseGeocodeAdvancedGeoPoint:(OCGeoPoint *)geoPoint
                               options:(NSDictionary<NSString *, id> *)options
                            completion:(OCGeocodingCompletionBlock)completion {
    
    if (!geoPoint) {
        dispatch_async(dispatch_get_main_queue(), ^{
            NSError *error = OCCreateError(OCOpenCageErrorCodeInvalidParameters, @"GeoPoint cannot be nil");
            completion(nil, error);
        });
        return;
    }
    
    [self reverseGeocodeAdvanced:geoPoint.latitude
                       longitude:geoPoint.longitude
                         options:options
                      completion:completion];
}

#pragma mark - Convenience Methods

- (void)coordinatesForAddress:(NSString *)address
                   completion:(OCCoordinateCompletionBlock)completion {
    [self forwardGeocodeQuery:address completion:^(OCGeocodingResponse *response, NSError *error) {
        if (error) {
            completion(nil, error);
        } else {
            OCGeoPoint *coordinate = response.firstResult.location;
            completion(coordinate, nil);
        }
    }];
}

- (void)addressForLatitude:(double)latitude
                 longitude:(double)longitude
                completion:(OCAddressCompletionBlock)completion {
    [self reverseGeocodeLatitude:latitude longitude:longitude completion:^(OCGeocodingResponse *response, NSError *error) {
        if (error) {
            completion(nil, error);
        } else {
            NSString *address = response.firstResult.formattedAddress;
            completion(address, nil);
        }
    }];
}

- (void)addressForGeoPoint:(OCGeoPoint *)geoPoint
                completion:(OCAddressCompletionBlock)completion {
    if (!geoPoint) {
        dispatch_async(dispatch_get_main_queue(), ^{
            NSError *error = OCCreateError(OCOpenCageErrorCodeInvalidParameters, @"GeoPoint cannot be nil");
            completion(nil, error);
        });
        return;
    }
    
    [self addressForLatitude:geoPoint.latitude longitude:geoPoint.longitude completion:completion];
}

- (void)testConnectivityWithCompletion:(OCConnectivityCompletionBlock)completion {
    NSString *pingURL = @"https://api.opencagedata.com/ping";
    NSURLRequest *request = [NSURLRequest requestWithURL:[NSURL URLWithString:pingURL]];
    
    NSURLSessionDataTask *task = [self.URLSession dataTaskWithRequest:request
                                                    completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            if (error) {
                completion(NO, error);
                return;
            }
            
            NSString *responseString = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
            BOOL isReachable = [responseString.lowercaseString containsString:@"pong"];
            completion(isReachable, nil);
        });
    }];
    
    [task resume];
}

#pragma mark - Batch Operations

- (void)batchForwardGeocodeAddresses:(NSArray<NSString *> *)addresses
               delayBetweenRequests:(NSTimeInterval)delayBetweenRequests
                      progressBlock:(OCBatchProgressBlock)progressBlock
                         completion:(OCBatchCompletionBlock)completion {
    
    if (!addresses || addresses.count == 0) {
        dispatch_async(dispatch_get_main_queue(), ^{
            completion(@{}, nil);
        });
        return;
    }
    
    NSMutableDictionary *results = [[NSMutableDictionary alloc] init];
    __block NSInteger completedCount = 0;
    NSInteger totalCount = addresses.count;
    
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        for (NSString *address in addresses) {
            dispatch_semaphore_t semaphore = dispatch_semaphore_create(0);
            
            [self coordinatesForAddress:address completion:^(OCGeoPoint *coordinate, NSError *error) {
                @synchronized(results) {
                    results[address] = coordinate ?: [NSNull null];
                    completedCount++;
                    
                    if (progressBlock) {
                        dispatch_async(dispatch_get_main_queue(), ^{
                            progressBlock(completedCount, totalCount);
                        });
                    }
                }
                dispatch_semaphore_signal(semaphore);
            }];
            
            dispatch_semaphore_wait(semaphore, DISPATCH_TIME_FOREVER);
            
            // Rate limiting delay
            if (delayBetweenRequests > 0 && completedCount < totalCount) {
                [NSThread sleepForTimeInterval:delayBetweenRequests];
            }
        }
        
        // Remove NSNull values and return results
        NSMutableDictionary *cleanResults = [[NSMutableDictionary alloc] init];
        for (NSString *key in results) {
            id value = results[key];
            if (![value isEqual:[NSNull null]]) {
                cleanResults[key] = value;
            }
        }
        
        dispatch_async(dispatch_get_main_queue(), ^{
            completion([cleanResults copy], nil);
        });
    });
}

- (void)batchReverseGeocodeGeoPoints:(NSArray<OCGeoPoint *> *)geoPoints
               delayBetweenRequests:(NSTimeInterval)delayBetweenRequests
                      progressBlock:(OCBatchProgressBlock)progressBlock
                         completion:(void (^)(NSDictionary<OCGeoPoint *, NSString *> *, NSError *))completion {
    
    if (!geoPoints || geoPoints.count == 0) {
        dispatch_async(dispatch_get_main_queue(), ^{
            completion(@{}, nil);
        });
        return;
    }
    
    NSMutableDictionary *results = [[NSMutableDictionary alloc] init];
    __block NSInteger completedCount = 0;
    NSInteger totalCount = geoPoints.count;
    
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        for (OCGeoPoint *geoPoint in geoPoints) {
            dispatch_semaphore_t semaphore = dispatch_semaphore_create(0);
            
            [self addressForGeoPoint:geoPoint completion:^(NSString *address, NSError *error) {
                @synchronized(results) {
                    results[geoPoint] = address ?: [NSNull null];
                    completedCount++;
                    
                    if (progressBlock) {
                        dispatch_async(dispatch_get_main_queue(), ^{
                            progressBlock(completedCount, totalCount);
                        });
                    }
                }
                dispatch_semaphore_signal(semaphore);
            }];
            
            dispatch_semaphore_wait(semaphore, DISPATCH_TIME_FOREVER);
            
            // Rate limiting delay
            if (delayBetweenRequests > 0 && completedCount < totalCount) {
                [NSThread sleepForTimeInterval:delayBetweenRequests];
            }
        }
        
        // Remove NSNull values and return results
        NSMutableDictionary *cleanResults = [[NSMutableDictionary alloc] init];
        for (OCGeoPoint *key in results) {
            id value = results[key];
            if (![value isEqual:[NSNull null]]) {
                cleanResults[key] = value;
            }
        }
        
        dispatch_async(dispatch_get_main_queue(), ^{
            completion([cleanResults copy], nil);
        });
    });
}

#pragma mark - Request Management

- (void)cancelAllRequests {
    [self.URLSession invalidateAndCancel];
}

#pragma mark - Private Methods

- (void)makeRequestWithParameters:(NSDictionary *)parameters 
                       completion:(OCGeocodingCompletionBlock)completion {
    
    NSURLComponents *components = [NSURLComponents componentsWithString:[self.configuration.baseURL stringByAppendingString:@"/json"]];
    
    NSMutableArray *queryItems = [[NSMutableArray alloc] init];
    for (NSString *key in parameters) {
        NSString *value = [parameters[key] description];
        [queryItems addObject:[NSURLQueryItem queryItemWithName:key value:value]];
    }
    components.queryItems = queryItems;
    
    NSURLRequest *request = [NSURLRequest requestWithURL:components.URL];
    
    NSURLSessionDataTask *task = [self.URLSession dataTaskWithRequest:request
                                                    completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [self handleResponse:response data:data error:error completion:completion];
        });
    }];
    
    [task resume];
}

- (void)handleResponse:(NSURLResponse *)response 
                  data:(NSData *)data 
                 error:(NSError *)error 
            completion:(OCGeocodingCompletionBlock)completion {
    
    if (error) {
        NSError *networkError = OCCreateErrorWithUnderlyingError(OCOpenCageErrorCodeNetworkError, 
                                                               @"Network request failed", error);
        completion(nil, networkError);
        return;
    }
    
    NSHTTPURLResponse *httpResponse = (NSHTTPURLResponse *)response;
    NSInteger statusCode = httpResponse.statusCode;
    
    // Handle HTTP errors
    if (statusCode != 200) {
        NSError *httpError = [self errorForHTTPStatusCode:statusCode responseData:data];
        completion(nil, httpError);
        return;
    }
    
    // Parse JSON response
    NSError *jsonError;
    NSDictionary *jsonResponse = [NSJSONSerialization JSONObjectWithData:data 
                                                                 options:0 
                                                                   error:&jsonError];
    if (jsonError || ![jsonResponse isKindOfClass:[NSDictionary class]]) {
        NSError *parseError = OCCreateErrorWithUnderlyingError(OCOpenCageErrorCodeInvalidResponse,
                                                             @"Invalid JSON response", jsonError);
        completion(nil, parseError);
        return;
    }
    
    // Create response object
    OCGeocodingResponse *geocodingResponse = [[OCGeocodingResponse alloc] initWithDictionary:jsonResponse];
    completion(geocodingResponse, nil);
}

- (NSError *)errorForHTTPStatusCode:(NSInteger)statusCode responseData:(NSData *)data {
    NSString *responseString = data ? [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding] : @"";
    
    switch (statusCode) {
        case 400:
            return OCCreateError(OCOpenCageErrorCodeInvalidParameters, 
                               [NSString stringWithFormat:@"Bad Request: %@", responseString]);
        case 401:
            return OCCreateError(OCOpenCageErrorCodeInvalidAPIKey, 
                               [NSString stringWithFormat:@"Invalid API key: %@", responseString]);
        case 402:
            return OCCreateError(OCOpenCageErrorCodeQuotaExceeded, 
                               [NSString stringWithFormat:@"Quota exceeded: %@", responseString]);
        case 403:
            return OCCreateError(OCOpenCageErrorCodeAccessDenied, 
                               [NSString stringWithFormat:@"Access denied: %@", responseString]);
        case 429:
            return OCCreateError(OCOpenCageErrorCodeRateLimitExceeded, 
                               [NSString stringWithFormat:@"Rate limit exceeded: %@", responseString]);
        case 500:
        case 502:
        case 503:
        case 504:
            return OCCreateError(OCOpenCageErrorCodeServerError, 
                               [NSString stringWithFormat:@"Server error (%ld): %@", (long)statusCode, responseString]);
        default:
            return OCCreateError(OCOpenCageErrorCodeUnknown, 
                               [NSString stringWithFormat:@"HTTP error %ld: %@", (long)statusCode, responseString]);
    }
}

@end

#pragma mark - OCOpenCageGeocoding Implementation

@implementation OCOpenCageGeocoding

+ (void)coordinatesForAddress:(NSString *)address
                       apiKey:(NSString *)apiKey
                   completion:(OCCoordinateCompletionBlock)completion {
    NSString *key = apiKey ?: [[NSBundle mainBundle] objectForInfoDictionaryKey:@"OCOpenCageAPIKey"];
    
    if (!key) {
        dispatch_async(dispatch_get_main_queue(), ^{
            NSError *error = OCCreateError(OCOpenCageErrorCodeInvalidParameters, 
                                         @"API key must be provided or set in Info.plist under OCOpenCageAPIKey");
            completion(nil, error);
        });
        return;
    }
    
    OCOpenCageClient *client = [[OCOpenCageClient alloc] initWithAPIKey:key];
    [client coordinatesForAddress:address completion:completion];
}

+ (void)addressForLatitude:(double)latitude
                 longitude:(double)longitude
                    apiKey:(NSString *)apiKey
                completion:(OCAddressCompletionBlock)completion {
    NSString *key = apiKey ?: [[NSBundle mainBundle] objectForInfoDictionaryKey:@"OCOpenCageAPIKey"];
    
    if (!key) {
        dispatch_async(dispatch_get_main_queue(), ^{
            NSError *error = OCCreateError(OCOpenCageErrorCodeInvalidParameters, 
                                         @"API key must be provided or set in Info.plist under OCOpenCageAPIKey");
            completion(nil, error);
        });
        return;
    }
    
    OCOpenCageClient *client = [[OCOpenCageClient alloc] initWithAPIKey:key];
    [client addressForLatitude:latitude longitude:longitude completion:completion];
}

+ (void)testConnectivityWithCompletion:(OCConnectivityCompletionBlock)completion {
    // Use a temporary client just for connectivity test
    OCOpenCageClient *client = [[OCOpenCageClient alloc] initWithAPIKey:@"test"];
    [client testConnectivityWithCompletion:completion];
}

@end