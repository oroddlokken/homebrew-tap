class Dogcatwindowbed < Formula
  include Language::Python::Virtualenv

  desc "File-based issue tracking for AI agents and humans"
  homepage "https://github.com/oroddlokken/dogcat"
  # Written by dogcat's scripts/update-homebrew at every release. Edit
  # scripts/homebrew-formula.rb.in in the dogcat repository instead.
  url "https://github.com/oroddlokken/dogcat/releases/download/v0.17.0-rc.2/dogcat-homebrew-0.17.0rc2.tar.gz"
  sha256 "98debd508a18e3d554a5a08c21797198e52d8c01c6e1838f061f8f11972d3f10"
  license "MIT"

  depends_on "python@3.14"

  conflicts_with "dogcat", because: "both install `dcat` and `dogcat`"

  # meteorjson's macOS wheel has no header room for the longer library ID that
  # Homebrew writes, and the install fails on it. This keeps the @rpath ID.
  preserve_rpath

  def install
    virtualenv_create(libexec, "python3.14", system_site_packages: false)
    pip = ["python3.14", "-m", "pip", "--python=#{libexec}/bin/python", "install", "--no-deps", "--no-cache-dir"]
    system(*pip, "--only-binary=:all:", "--require-hashes", "-r", "requirements.txt")
    system(*pip, *Dir["dogcat-*.whl"])
    bin.install_symlink libexec/"bin/dcat", libexec/"bin/dogcat"
    generate_completions_from_executable(bin/"dcat", shell_parameter_format: :typer)
    # On the first Tab press zsh loads this file, and Typer's version only registers
    # the completion function. The added line also calls it.
    (zsh_completion/"_dcat").append_lines '_dcat_completion "$@"'
  end

  test do
    system bin/"dcat", "init"
    system bin/"dcat", "create", "Homebrew test issue"
    assert_match "Homebrew test issue", shell_output("#{bin}/dcat list")
    system libexec/"bin/python", "-c", "import dogcat.stream, dogcat.tui.dashboard"
  end
end
