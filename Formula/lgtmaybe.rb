class Lgtmaybe < Formula
  include Language::Python::Virtualenv

  desc "Provider-agnostic pull request reviewer with keyless cloud auth"
  homepage "https://lgtmaybe.coles.codes/"
  url "https://files.pythonhosted.org/packages/be/13/e31038e1bddd276aca6348d03fe46201503bfd952aa1233e4608e4f237a8/lgtmaybe-4.16.0.tar.gz"
  sha256 "f3ba6621ca818ee7be2ecad4c9d74f9a6428dd73123249f4f4a9a3b66ea83770"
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
           "lgtmaybe[mcp] @ https://files.pythonhosted.org/packages/20/5e/cede2c26a845dd644a6031b4c2bd35ece8b836b1b3a4a64bdde1b9a3de8c/lgtmaybe-4.16.0-py3-none-any.whl#sha256=8424164aea4e7b0dcaf09a1aeb43224189323a848678a776a4190944f79434d1"
    bin.install_symlink libexec/"bin/lgtmaybe"
  end

  test do
    assert_match "Usage", shell_output("#{bin}/lgtmaybe --help")
  end
end
