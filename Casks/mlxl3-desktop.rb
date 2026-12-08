cask "mlxl3-desktop" do
  version "2.5.19,118"
  sha256 "fa21009eae8ddbe0374a01d3c6fc40a75559a8bca0aff711076a13d3c6053f29"

  url "https://github.com/0xZKnw/mlxl3/releases/download/v#{version.csv.first}/MLXL3-Desktop-v#{version.csv.first}-b#{version.csv.second}-Apple-Silicon.dmg"
  name "MLXL3 Desktop"
  desc "Run EXL3 and MLX language models locally"
  homepage "https://mlxl3.0xzknw.tech/"

  # Engine releases are published with --latest=false, so the latest GitHub
  # release is always a Desktop release. The build number only appears in the
  # asset name.
  livecheck do
    url :url
    regex(/^MLXL3-Desktop-v(\d+(?:\.\d+)+)-b(\d+)-Apple-Silicon\.dmg$/i)
    strategy :github_latest do |json, regex|
      json["assets"]&.map do |asset|
        match = asset["name"]&.match(regex)
        next if match.nil?

        "#{match[1]},#{match[2]}"
      end
    end
  end

  # The app checks GitHub releases and installs its own updates.
  auto_updates true
  depends_on arch: :arm64
  depends_on macos: :tahoe

  app "MLXL3 Desktop.app"

  zap trash: [
    "~/Library/Application Support/io.mlxl3.desktop",
    "~/Library/Caches/io.mlxl3.desktop",
    "~/Library/HTTPStorages/io.mlxl3.desktop",
    "~/Library/Logs/MLXL3",
    "~/Library/Preferences/io.mlxl3.desktop.plist",
    "~/Library/Saved Application State/io.mlxl3.desktop.savedState",
  ]

  caveats <<~EOS
    MLXL3 Desktop requires macOS 26.2 or later.

    The app is ad-hoc signed, not notarized. If macOS blocks the first launch,
    open System Settings → Privacy & Security and click "Open Anyway".

    The command-line engine is a separate formula:
      brew install 0xzknw/mlxl3/mlxl3

    `brew uninstall --zap` also deletes downloaded models and conversations.
  EOS
end
