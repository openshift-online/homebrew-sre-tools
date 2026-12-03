class RosaBoundary < Formula
  desc "Manage internal ROSA investigation workspaces and sessions"
  homepage "https://github.com/openshift-online/rosa-boundary"
  # No versioned releases yet: stable is pinned to a main-branch commit and
  # should be re-pinned (url + version + sha256) until upstream starts tagging.
  url "https://github.com/openshift-online/rosa-boundary/archive/313d440548801f103af8ddb3030e8167bd3d3d6d.tar.gz"
  version "20261203-313d440"
  sha256 "3160362ca1fa88d7d0a88da1758c30e3160e7671992373dde32e40b964c8c55b"
  head "https://github.com/openshift-online/rosa-boundary.git", branch: "main"

  livecheck do
    skip "No versioned releases yet; stable is pinned to a commit"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "0"
    ENV["GOFLAGS"] = "-mod=readonly"

    ldflags = %W[
      -X github.com/openshift-online/rosa-boundary/internal/cmd.Version=#{version}
    ]

    system "go", "build", *std_go_args(ldflags:), "./cmd/rosa-boundary/"
    generate_completions_from_executable(bin/"rosa-boundary", "completion")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/rosa-boundary version")
  end
end
