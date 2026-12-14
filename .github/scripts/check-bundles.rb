# frozen_string_literal: true

# Run with brew ruby. Exercise the actual cask without changing the tap or installing an app.
require "cask/cask_loader"

source = File.read("Casks/mlxl3-desktop.rb")
{ "2.5.20,119" => "MLXL3 Desktop.app", "3.0.0,136" => "Trellis Desktop.app",
  "10.0.0,400" => "Trellis Desktop.app" }.each do |version, expected|
  content = source.sub(/^  version ".*"$/, %Q(  version "#{version}"))
  cask = Cask::CaskLoader::FromContentLoader.new(content).load(config: nil)
  apps = cask.artifacts.grep(Cask::Artifact::App).map { |app| app.source.basename.to_s }
  abort "#{version}: #{apps.inspect}" if cask.version.to_s != version || apps != [expected]
  puts "#{version} -> #{expected}"
end
