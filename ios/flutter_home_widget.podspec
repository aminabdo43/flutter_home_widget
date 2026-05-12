Pod::Spec.new do |s|
  s.name             = 'flutter_home_widget'
  s.version          = '0.1.1'
  s.summary          = 'iOS home-screen widget bridge for Flutter with App Group sync, deep-link callbacks, and device-lock state.'
  s.description      = <<-DESC
A Flutter plugin for iOS home-screen widgets: App Group UserDefaults sync,
WidgetCenter reload, widget-tap deep-link forwarding, and built-in device-lock
state handling for rendering protected-data fallbacks in widget extensions.
                       DESC
  s.homepage         = 'https://github.com/aminabdo43/flutter_home_widget'
  s.license          = { :type => 'BSD-3-Clause', :file => '../LICENSE' }
  s.author           = { 'Amin Abdo' => 'aminabdo43@gmail.com' }
  s.source           = { :git => 'https://github.com/aminabdo43/flutter_home_widget.git', :tag => s.version.to_s }
  s.source_files = 'Classes/**/*'
  s.dependency 'Flutter'
  s.platform = :ios, '13.0'

  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }
  s.swift_version = '5.0'
end
