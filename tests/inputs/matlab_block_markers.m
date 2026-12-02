function y = matlab_block_markers(x)
    y = x; %{ this line only has a trailing comment
    y = y + 1;
    %{
    An outer block comment.
    %} followed by text does not end the block
    y = 0;
    %{
    An inner block comment.
    %}
    Still in the outer block.
    %}
    %{ followed by text does not start a block
    disp('%{');
    y = y + 2;
end
