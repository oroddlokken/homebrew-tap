class Cboard2 < Formula
  include Language::Python::Virtualenv

  desc "Terminal dashboard over every git repo on your disk"
  homepage "https://github.com/oroddlokken/cboard2"
  # Written by cboard2's scripts/update-homebrew at every release. Edit
  # scripts/homebrew-formula.rb.in in the cboard2 repository instead.
  url "https://github.com/oroddlokken/cboard2/releases/download/v0.3.0/cboard2-homebrew-0.3.0.tar.gz"
  sha256 "36592b6f6522a161cca703274444738e7cdc67ab3671894bd8736833375eb815"
  license "MIT"

  depends_on "python@3.14"

  def install
    virtualenv_create(libexec, "python3.14", system_site_packages: false)
    pip = ["python3.14", "-m", "pip", "--python=#{libexec}/bin/python", "install", "--no-deps", "--no-cache-dir"]
    system(*pip, "--only-binary=:all:", "--require-hashes", "-r", "requirements.txt")
    system(*pip, *Dir["cboard2-*.whl"])
    bin.install_symlink libexec/"bin/cboard"
  end

  test do
    system "git", "init", testpath/"git/brewtest"
    assert_match "brewtest", shell_output("#{bin}/cboard ls")
    # cboard ls does not import Textual, so import the dashboard as well.
    system libexec/"bin/python", "-c", "import cboard2.app"
  end
end
