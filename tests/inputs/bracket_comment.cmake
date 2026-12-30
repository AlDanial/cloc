# https://cmake.org/cmake/help/latest/manual/cmake-language.7.html#bracket-comment
#[=======================================================================[.rst:
Bracket comment
---------------

A bracket comment at the start of a line.
``[[name]]`` does not end it,
so this line is a comment too.
#]=======================================================================]

cmake_minimum_required(VERSION 3.10)

function(example)
  #[[ an indented bracket comment
  over two lines ]]
  message(STATUS "one")
endfunction()

##[[ a line comment: the lines below are code
example()
#]]
#[[ two comments ]] #[[ on one line ]]
example()
example(one
#[[
a comment between arguments ]] two)
example() #[=[
#[[ this opens nothing
#]=]
example()
set(a "#[[")
set(b "]] #[[")
example()
