::  /lib/mcp-import: shared steps of the import-mcp-* tools
::
/-  spider
/+  io=strandio
=,  strand=strand:spider
|%
::
::  +offering: the running agents on .desk, other than %mcp-server,
::  whose /x/mcp/<kind> scry lists at least one feature of type .mol.
::  an agent that serves no such path crashes the scry, and +mule
::  cannot catch a failed scry, so each agent is asked in a child
::  thread. some agents answer every path, so clam what comes back
++  offering
  |*  [=desk kind=?(%tools %prompts %resources %templates) mol=mold]
  =/  m  (strand ,(list dude:gall))
  ^-  form:m
  ;<  =bowl:spider  bind:m  get-bowl:io
  =/  dudes=(list dude:gall)
    %+  murn
      ~(tap in .^((set [dude:gall ?]) %ge /(scot %p our.bowl)/[desk]/(scot %da now.bowl)/$))
    |=  [=dude:gall live=?]
    ?.  &(live !=(%mcp-server dude))
      ~
    `dude
  =|  found=(list dude:gall)
  |-  ^-  form:m
  ?~  dudes
    (pure:m (flop found))
  =/  =shed:khan
    =/  n  (strand ,vase)
    ;<  got=(list *)  bind:n
      (scry:io (list *) /gx/[i.dudes]/mcp/[kind]/noun)
    (pure:n !>(?=(^ ;;((list mol) got))))
  ;<  ~  bind:m
    (send-thread:io q.byk.bowl shed /import/[i.dudes])
  ;<  [* =sign-arvo]  bind:m  take-sign-arvo:io
  ?>  ?=([%khan %arow *] sign-arvo)
  =?  found  ?&(?=(%& -.p.sign-arvo) !<(? q.p.p.sign-arvo))
    [i.dudes found]
  $(dudes t.dudes)
--
