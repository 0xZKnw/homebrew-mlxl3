class Mlxl3 < Formula
  desc "EXL3 inference engine and OpenAI-compatible server for Apple Silicon"
  homepage "https://mlxl3.0xzknw.tech/"
  url "https://github.com/0xZKnw/mlxl3/releases/download/engine-v2.0.40/MLXL3-Engine-v2.0.40-arm64.tar.gz"
  version "2.0.40"
  sha256 "a1259b6b6f0c1c415f49918fe25954041740cb0552e24ccba7a34fcd4dfb866f"
  license all_of: ["MIT", "Apache-2.0"]

  # Desktop releases use v* tags; engine releases use engine-v* tags and are
  # never marked as the latest GitHub release.
  livecheck do
    url :stable
    regex(/^engine-v(\d+(?:\.\d+)+)$/i)
    strategy :github_releases
  end

  depends_on arch: :arm64
  depends_on macos: :tahoe

  def install
    # Prebuilt runtime: the executable loads @rpath/libmlx.dylib from its own
    # directory and MLX looks for mlx.metallib next to libmlx.dylib, so the five
    # files stay together in libexec.
    libexec.install "mlxl3", "libmlx.dylib", "libjaccl.dylib", "mlx.metallib", "engine.json"
    bin.write_exec_script libexec/"mlxl3"
  end

  def caveats
    <<~EOS
      mlxl3 requires macOS 26.2 or later.
      Registered models are kept in ~/.config/mlxl3 (override with MLXL3_HOME).
    EOS
  end

  test do
    info = JSON.parse(shell_output("#{bin}/mlxl3 runtime-info"))
    assert_equal version.to_s, info["version"]
    assert_equal "aarch64", info["architecture"]
    assert_equal 1, info["bridge_protocol"]
  end
end
