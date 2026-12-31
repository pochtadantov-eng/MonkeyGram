load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library")

swift_library(
    name = "MonkeyGram",
    module_name = "MonkeyGram",
    srcs = glob(
        ["Sources/**/*.swift"],
    ),
    copts = [
        "-O",
    ],
    visibility = [
        "//visibility:public",
    ],
)
