# frozen_string_literal: true

cask "mlxl3-desktop" do
  version "2.5.20,119"
  sha256 "5f2697e1d669059640bd7df2be520d9a975fe5642caf01141b1467d0496a207b"

  url "https://github.com/0xZKnw/trellis/releases/download/v#{version.csv.first}/MLXL3-Desktop-v#{version.csv.first}-b#{version.csv.second}-Apple-Silicon.dmg"
  name "Trellis Desktop"
  name "MLXL3 Desktop"
  desc "Run EXL3 and MLX language models locally"
  homepage "https://trellis.0xzknw.tech/"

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

  if version.major.to_i >= 3
    app "Trellis Desktop.app"
  else
    app "MLXL3 Desktop.app"
  end

  zap trash: [
    "~/Library/Application Support/io.mlxl3.desktop",
    "~/Library/Caches/io.mlxl3.desktop",
    "~/Library/HTTPStorages/io.mlxl3.desktop",
    "~/Library/Logs/MLXL3",
    "~/Library/Preferences/io.mlxl3.desktop.plist",
    "~/Library/Saved Application State/io.mlxl3.desktop.savedState",
  ]

  caveats <<~EOS
    Desktop requires macOS 26.2 or later.

    The app is ad-hoc signed, not notarized. If macOS blocks the first launch,
    open System Settings → Privacy & Security and click "Open Anyway".

    The command-line engine is a separate formula:
      brew install 0xzknw/mlxl3/mlxl3

    `brew uninstall --zap` also deletes downloaded models and conversations.
  EOS
end
