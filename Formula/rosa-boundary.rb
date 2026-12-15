class RosaBoundary < Formula
  desc "Manage internal ROSA investigation workspaces and sessions"
  homepage "https://github.com/openshift-online/rosa-boundary"
  # No versioned releases yet: stable is pinned to a main-branch commit and
  # should be re-pinned (url + version + sha256) until upstream starts tagging.
  url "https://github.com/openshift-online/rosa-boundary.git",
    revision: "0f4e38db1e89a235bd3df50b07b94363911d1bc1"
  version "20261215"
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
