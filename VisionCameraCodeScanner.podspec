require "json"

package = JSON.parse(File.read(File.join(__dir__, "package.json")))
# npm trusted publishing needs "repository" as an object ({ "type", "url" }).
repository = package["repository"]
repository = repository["url"] if repository.is_a?(Hash)
repository = repository.sub(/\Agit\+/, "")

Pod::Spec.new do |s|
  s.name         = "VisionCameraCodeScanner"
  s.version      = package["version"]
  s.summary      = package["description"]
  s.homepage     = package["homepage"]
  s.license      = package["license"]
  s.authors      = package["author"]

  s.platforms    = { :ios => "12.4" }
  s.source       = { :git => repository, :tag => "v#{s.version}" }

  s.source_files = "ios/**/*.{h,m,mm,swift}"

  install_modules_dependencies(s)
  s.dependency "VisionCamera"
end
