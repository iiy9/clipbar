class Clipbar < Formula
  desc "Simple clipboard history kept in memory only"
  homepage "https://github.com/iiy9/clipbar"
  url "https://github.com/iiy9/clipbar/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "edf4f74133fc8d793ff176ad503e4f9dadca9e8f37897f70000fd346613416d0"
  license "MIT"

  depends_on arch: :arm64
  depends_on macos: :tahoe

  def install
    system "./build.sh"
    prefix.install "build/Clipbar.app"
    inreplace "clipbar", "@APP@", opt_prefix/"Clipbar.app"
    bin.install "clipbar"
  end

  def caveats
    <<~EOS
      To put Clipbar in /Applications and open it, run:
        clipbar
      Run it again after each upgrade.
    EOS
  end

  test do
    assert_match "Usage", shell_output("#{bin}/clipbar help 2>&1", 1)
  end
end
