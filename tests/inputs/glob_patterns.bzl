"""Glob patterns contain the markers of C comments."""

def library():
    native.cc_library(
        name = "library",
        srcs = native.glob(["src/*.cc"]),
        # a comment
        hdrs = native.glob(["include/*/api.h"]),
    )
