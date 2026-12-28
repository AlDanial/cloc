"""Glob patterns contain the markers of C comments."""
from glob import glob

# a comment
rule merge:
    input: glob("data/*.csv")
    output: "merged.csv"
    params: extra=glob("extra/*/a.csv")
    shell: "cat {input} {params.extra} > {output}"
