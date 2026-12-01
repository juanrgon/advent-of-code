-module(aoc_ffi).
-export([read_stdin/0, args/0]).

%% All of stdin as a UTF-8 binary (a Gleam String).
read_stdin() ->
    ok = io:setopts(standard_io, [binary, {encoding, unicode}]),
    read_stdin([]).

read_stdin(Acc) ->
    case io:get_chars(standard_io, '', 65536) of
        eof -> unicode:characters_to_binary(lists:reverse(Acc));
        {error, Reason} -> erlang:error({stdin, Reason});
        Data -> read_stdin([Data | Acc])
    end.

%% Arguments passed after -extra on the erl command line.
args() ->
    [unicode:characters_to_binary(A) || A <- init:get_plain_arguments()].
