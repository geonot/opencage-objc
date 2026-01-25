Pod::Spec.new do |spec|
  spec.name                  = "OpenCageGeocoding"
  spec.version               = "1.0.0"
  spec.summary               = "Objective-C SDK for the OpenCage Geocoding API"
  spec.description           = <<-DESC
    A comprehensive Objective-C SDK for the OpenCage Geocoding API. Provides forward geocoding, 
    reverse geocoding, and utility functions with proper Foundation patterns and block-based callbacks.
    Perfect for iOS and macOS applications that need reliable geocoding functionality.
  DESC

  spec.homepage              = "https://github.com/geonot/opencage-objc"
  spec.license               = { :type => "MIT", :file => "LICENSE" }
  spec.author                = { "Rome Stone" => "fractalattice@gmail.com" }

  spec.ios.deployment_target = "11.0"
  spec.osx.deployment_target = "10.13"
  spec.tvos.deployment_target = "11.0"
  spec.watchos.deployment_target = "4.0"

  spec.source                = { :git => "https://github.com/geonot/opencage-objc.git", :tag => "#{spec.version}" }
  spec.source_files          = "OpenCageGeocoding/*.{h,m}"
  spec.public_header_files   = "OpenCageGeocoding/OpenCageGeocoding.h"
  
  spec.framework             = "Foundation"
  spec.requires_arc          = true

  spec.pod_target_xcconfig = {
    'DEFINES_MODULE' => 'YES',
    'OTHER_CFLAGS' => '-DOPENcage_VERSION=@\"#{spec.version}\"'
  }

  spec.test_spec 'Tests' do |test_spec|
    test_spec.source_files = 'Tests/**/*.{h,m}'
    test_spec.framework = 'XCTest'
  end
end
