"""Glob patterns contain the markers of C comments."""
import glob

# neither of the next lines is a comment
sources = glob.glob("src/*.py")
tests = glob.glob("tests/*/test_*.py")


def show(names):
    '''
    Print one name per line.
    '''
    for name in names:
        print(name)


show(sources + tests)
