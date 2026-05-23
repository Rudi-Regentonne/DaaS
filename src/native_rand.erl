-module(native_rand).

-export([uniform_int/1]).

uniform_int(Max) when is_integer(Max), Max > 0 ->
    crypto:strong_rand_range(Max);
uniform_int(_) ->
    0.
