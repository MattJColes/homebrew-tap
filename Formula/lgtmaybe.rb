class Lgtmaybe < Formula
  include Language::Python::Virtualenv

  desc "Provider-agnostic pull request reviewer with keyless cloud auth"
  homepage "https://lgtmaybe.coles.codes/"
  url "https://files.pythonhosted.org/packages/a1/ec/405d0ca8e8af169a2b5c6c0eec4042072d378afcd67d65ca7bdbf3fce079/lgtmaybe-4.17.1.tar.gz"
  sha256 "3813ca18bffed7ff47430f1a8d005148cf44c56c76fcd7e20b28fd7cdd3ddab6"
  license "MIT"

  # The dependency wheels ship prebuilt extension dylibs (e.g. jiter) whose
  # install names use @rpath and lack header padding, so Homebrew cannot rewrite
  # them to an absolute path ("Failed to fix install linkage"). Preserve the
  # @rpath ids — they resolve correctly from the venv's fixed location anyway.
  preserve_rpath

  depends_on "ast-grep"
  depends_on "python@3.12"

  def install
    # lgtmaybe's dependency tree includes Rust extensions (tokenizers, hf-xet,
    # and litellm >= 1.92, itself a compiled package — Linux-only wheels at
    # 1.92, cp310-abi3 wheels covering macOS from 1.101.0) whose sdists
    # cannot build inside Homebrew's sandbox (no Cargo), so install lgtmaybe
    # and its dependencies from upstream PyPI wheels into an isolated
    # virtualenv. --prefer-binary makes pip back off to the newest version
    # that has a macOS-compatible wheel instead of grabbing a newer sdist it
    # would then fail to compile. The venv is created plainly so ensurepip
    # provides pip. lgtmaybe itself is named by wheel URL, so a new release
    # installs even while PyPI's index still serves a page without it.
    system "python3.12", "-m", "venv", libexec
    system libexec/"bin/python", "-m", "pip", "install", "--prefer-binary",
           "lgtmaybe[mcp] @ https://files.pythonhosted.org/packages/91/bc/d7712b595752c1bb3952d8eafab8f5c37f254cdf8d84382636875f0ee74b/lgtmaybe-4.17.1-py3-none-any.whl#sha256=52509a22912fff65a6c939944fcb28f3014e920491e946efb421784f5e1fc283"
    bin.install_symlink libexec/"bin/lgtmaybe"
  end

  test do
    assert_match "Usage", shell_output("#{bin}/lgtmaybe --help")
  end
end
