# Evaluates VisionCameraCodeScanner.podspec without CocoaPods or React Native
# installed, and checks the values apps' `pod install` depends on. Catches a
# podspec that breaks on a package.json change (e.g. "repository" becoming an
# object for npm trusted publishing broke 0.1.11).
require "json"

module Pod
  class Spec
    attr_accessor :name, :version, :summary, :homepage, :license, :authors,
                  :platforms, :source, :source_files

    def initialize
      yield self
    end

    def dependency(*); end
  end
end

def install_modules_dependencies(_spec); end

root = File.expand_path("..", __dir__)
path = File.join(root, "VisionCameraCodeScanner.podspec")
spec = eval(File.read(path), binding, path)
package = JSON.parse(File.read(File.join(root, "package.json")))

errors = []
errors << "version #{spec.version.inspect} != package.json #{package["version"]}" unless spec.version == package["version"]
git = spec.source.is_a?(Hash) ? spec.source[:git] : nil
errors << "source[:git] must be a https URL string, got #{git.inspect}" unless git.is_a?(String) && git.start_with?("https://")
%i[name summary homepage license].each do |field|
  value = spec.public_send(field)
  errors << "#{field} must be a non-empty string, got #{value.inspect}" unless value.is_a?(String) && !value.empty?
end

if errors.empty?
  puts "podspec OK: #{spec.name} #{spec.version} #{git}"
else
  warn errors.map { |e| "podspec: #{e}" }
  exit 1
end
