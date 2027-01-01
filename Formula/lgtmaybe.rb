class Lgtmaybe < Formula
  include Language::Python::Virtualenv

  desc "Provider-agnostic pull request reviewer with keyless cloud auth"
  homepage "https://lgtmaybe.coles.codes/"
  url "https://files.pythonhosted.org/packages/c9/6c/ddfde3fb9644127b5113c1d55096d01479a09f542050f87617bc675fcd90/lgtmaybe-4.17.0.tar.gz"
  sha256 "8d2f7fc37139de08e999a8ddf0290e0c8d22d48d59bbd110cbf60875dd12af5c"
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
           "lgtmaybe[mcp] @ https://files.pythonhosted.org/packages/a4/e8/8aa5bb1e0425ce4d9abb8cd7bcd9e2266fc0b0df59ec691aad605d6b634a/lgtmaybe-4.17.0-py3-none-any.whl#sha256=92b8c50321ae32dfbaa15e14677ff385def5d0ecefcee625498a2ec218305032"
    bin.install_symlink libexec/"bin/lgtmaybe"
  end

  test do
    assert_match "Usage", shell_output("#{bin}/lgtmaybe --help")
  end
end
