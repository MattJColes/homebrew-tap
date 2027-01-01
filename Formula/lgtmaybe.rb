class Lgtmaybe < Formula
  include Language::Python::Virtualenv

  desc "Provider-agnostic pull request reviewer with keyless cloud auth"
  homepage "https://lgtmaybe.coles.codes/"
  url "https://files.pythonhosted.org/packages/75/92/0e115e525b0467e03392d0b430bb35e5ad3cc98941a10e616fd9bee23d40/lgtmaybe-4.15.0.tar.gz"
  sha256 "2401b298a97f333c70d54c25f3dea57f7a95aa6b3cbdfa8b668537a91004bc7a"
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
           "lgtmaybe[mcp] @ https://files.pythonhosted.org/packages/6c/2b/ceee8ea5fa84e7d2cfeb7756d52b5507fcf8f0a799351a732c9b8ce1c06e/lgtmaybe-4.15.0-py3-none-any.whl#sha256=60cc104f0c0a91ddeb59b09721b24f41e00b9f2d27d359be0ba099e6e23c105a"
    bin.install_symlink libexec/"bin/lgtmaybe"
  end

  test do
    assert_match "Usage", shell_output("#{bin}/lgtmaybe --help")
  end
end
