::  %mcp-action: what a ui pokes %mcp-server with
::
/-  mcp
=>  |%
    ++  to-kind
      |=  k=@t
      ^-  kind:known:mcp
      ?+  k  ~|(mcp-bad-kind+k !!)
        %'tool'      %tool
        %'prompt'    %prompt
        %'resource'  %resource
        %'template'  %resource-template
      ==
    --
|_  act=action:mcp
++  grad  %noun
++  grow
  |%
  ++  noun  act
  --
++  grab
  |%
  ++  noun  action:mcp
  ++  json
    |=  jon=^json
    ^-  action:mcp
    =,  dejs:format
    ;;  action:mcp
    %.  jon
    %-  of
    :~  [%install-known (ot ~[desk+(se %tas) kind+(cu to-kind so) label+so])]
        [%delete-tool so]
        [%delete-prompt so]
        [%delete-resource so]
        [%delete-template so]
    ==
  --
--
