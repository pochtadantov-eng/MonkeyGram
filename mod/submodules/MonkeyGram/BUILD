load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library")
load("@rules_cc//cc:objc_library.bzl", "objc_library")

objc_library(
    name = "MonkeyGramBootstrap",
    srcs = [
        "Sources/MonkeyGramBootstrap.m",
    ],
    hdrs = [
        "Sources/MonkeyGramBootstrap.h",
    ],
    includes = [
        "Sources",
    ],
    sdk_frameworks = [
        "UIKit",
        "Foundation",
    ],
    alwayslink = True,
    visibility = [
        "//visibility:public",
    ],
)

swift_library(
    name = "MonkeyGram",
    module_name = "MonkeyGram",
    srcs = glob(
        ["Sources/**/*.swift"],
    ),
    copts = [
        "-O",
    ],
    deps = [
        ":MonkeyGramBootstrap",
    ],
    visibility = [
        "//visibility:public",
    ],
    alwayslink = True,
)
