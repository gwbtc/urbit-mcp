/-  mcp, mcp-proxy, sole, spider
/+  dbug, verb, server, default-agent, pf=pretty-file, io=strandio,
    jut=json-utils, *rpc, beam-uri=uri-beam, fine-uri=uri-fine,
    scry-uri=uri-scry, aq=mcp-aqua, dj=mcp-dojo, ma=mcp-arguments,
    mm=mcp-mime
::
::  default features are imported with /~
::  to force rebuilds when they're added or changed
/~  fil-tools     tool:mcp               /fil/mcp/tools
/~  fil-prompts   prompt:mcp             /fil/mcp/prompts
/~  fil-res-beam  resource:mcp           /fil/mcp/resources/beam
/~  fil-res-scry  resource:mcp           /fil/mcp/resources/scry
/~  fil-res-docs  resource:mcp           /fil/mcp/resources/urbit-docs
/~  fil-tpl-scry  template:resource:mcp  /fil/mcp/templates/scry
/~  fil-tpl-fine  template:resource:mcp  /fil/mcp/templates/fine
::
/$  tools-to-json      %mcp-tools      %json
/$  prompts-to-json    %mcp-prompts    %json
/$  resources-to-json  %mcp-resources  %json
/$  templates-to-json  %mcp-templates  %json
::
|%
::
::  replace .old entries with .new entries that share .key, and drop
::  .old entries whose key is in .gone
++  merge-features
  |*  [new=(list) old=(set) gone=(set @t) key=$-(* @t)]
  ^+  old
  ::  Empty old must exit before the skip gate below is built: its
  ::  sample type is _(head ~(tap in old)), and a $_ bunt EVALUATES
  ::  the expression — head of an empty tap crashes. Every fresh
  ::  install has empty sets, so on-init died in gall while upgrades
  ::  (non-empty state via on-load) sailed through. That asymmetry is
  ::  why this bug survived on long-lived ships.
  ?:  =(~ old)  (silt new)
  =/  keys  (silt (turn new key))
  %-  silt
  %+  weld  new
  %+  skip  ~(tap in old)
  |=  o=_(head ~(tap in old))
  |((~(has in keys) (key o)) (~(has in gone) (key o)))
::
++  mcp-protocol-version  %'2026-07-28'
::
++  supported-versions  ~['2026-07-28' '2025-11-25']
::
::  required cache hints in ms
++  cache-ttl-lists     300.000
++  cache-ttl-discover  3.600.000
::
::  the raw json-rpc id travels on wires as a jammed @uw
++  cue-wire-id
  |=  t=@ta
  ^-  json
  ;;(json (cue (slav %uw t)))
::
::  generate mcp server info
++  server-info-json
  |=  our=@p
  ^-  json
  %-  pairs:enjs:format
  :~  ['name' s+(server-name:mcp-proxy our)]
      ['version' s+'1.0.0']
  ==
::
::  wrap a result body with the fields the 2026-07-28 spec
::  requires on every result: resultType, server
::  identity in _meta, and caching hints when given
++  wrap-result
  |=  [our=@p id=json body=json cache=(unit @ud)]
  ^-  json
  ?>  ?=([%o *] body)
  =/  fields=(map @t json)  p.body
  =.  fields  (~(put by fields) 'resultType' s+'complete')
  =.  fields
    %+  ~(put by fields)  '_meta'
    (frond:enjs:format 'io.modelcontextprotocol/serverInfo' (server-info-json our))
  =?  fields  ?=(^ cache)
    %-  ~(gas by fields)
    :~  ['ttlMs' (numb:enjs:format u.cache)]
        ['cacheScope' s+'private']
    ==
  (result:rpc id [%o fields])
::
++  print-tang-to-wain
  |=  =tang
  ^-  wain
  %-  zing
  %+  turn
    tang
  |=  =tank
  %+  turn
    (wash [0 80] tank)
  |=  =tape
  (crip tape)
::
++  mark-mime
  |=  =mark
  ^-  @t
  ?+  mark  'application/octet-stream'
    %css   'text/css'
    %hoon  'text/hoon'
    %html  'text/html'
    %js    'text/javascript'
    %json  'application/json'
    %md    'text/markdown'
    %txt   'text/plain'
    %xml   'application/xml'
  ==
::
++  loopback-authority
  |=  authority=tape
  ^-  ?
  =/  suffix=(unit tape)
    ?:  =("localhost" (scag 9 authority))
      `(slag 9 authority)
    ?:  =("127.0.0.1" (scag 9 authority))
      `(slag 9 authority)
    ?:  =("[::1]" (scag 5 authority))
      `(slag 5 authority)
    ~
  ?~  suffix  %.n
  ?~  u.suffix  %.y
  ?.  =(':' i.u.suffix)  %.n
  ?=(^ (rush (crip t.u.suffix) dim:ag))
::
++  loopback-origin
  |=  origin=@t
  ^-  ?
  =/  origin-tape=tape  (trip origin)
  ?:  =("http://" (scag 7 origin-tape))
    (loopback-authority (slag 7 origin-tape))
  ?:  =("https://" (scag 8 origin-tape))
    (loopback-authority (slag 8 origin-tape))
  %.n
::
::
::  +local-desk: .desk if this ship has it, else %base
++  local-desk
  |=  [our=@p now=@da =desk]
  ^-  ^desk
  ?:  (~(has in .^((set ^desk) %cd /(scot %p our)//(scot %da now))) desk)
    desk
  %base
::
::  +read-card: answer resources/read with the page .get reads at .uri
::  and the thread's time, converted to %mime with the marks in the
::  beak .get names, or with .fail's json. both run on a thread, where
::  a failed scry in .get fails the thread instead of the agent's event
++  read-card
  |=  [our=@p eyre-id=@ta rpc-id=json uri=@t get=$-(@da [beak page]) fail=$-(tang json)]
  ^-  card
  :*  %pass  /response/resource/mime/[eyre-id]/(scot %uw (jam rpc-id))
      %arvo  %k  %lard  %base
      =/  m  (strand:spider ,vase)
      ^-  form:m
      ;<  now=@da  bind:m  get-time:io
      =/  [=beak =page]  (get now)
      ;<  res=(each mime tang)  bind:m  (page-to-mime:mm beak page)
      %-  pure:m
      !>  ^-  json
      ?-  -.res
        %|  (fail p.res)
      ::
          %&
        %:  wrap-result
            our
            rpc-id
            (frond:enjs:format 'contents' a+~[(contents:mm uri p.res)])
            `0
        ==
      ==
  ==
::
::  +clay-read: answer resources/read with a clay read of .uri,
::  converted with the marks in .desk or else pretty-printed
++  clay-read
  |=  [our=@p now=@da eyre-id=@ta rpc-id=json uri=@t =desk =riot:clay]
  ^-  (list card)
  ?~  riot
    %+  send-event
      eyre-id
    %:  wrap-result
        our
        rpc-id
        %+  frond:enjs:format
          'contents'
        :-  %a
        :~  %-  pairs:enjs:format
            :~  ['uri' s+uri]
                ['mimeType' s+'text/plain']
                ['text' s+'Failed to fetch file.']
            ==
        ==
        `0
    ==
  :_  ~
  %:  read-card
      our
      eyre-id
      rpc-id
      uri
      |=(@da [[our (local-desk our now desk) da+now] p.r.u.riot q.q.r.u.riot])
      |=  tang
      %:  wrap-result
          our
          rpc-id
          %+  frond:enjs:format
            'contents'
          :-  %a
          :~  %-  pairs:enjs:format
              :~  ['uri' s+uri]
                  ['mimeType' s+(mark-mime p.r.u.riot)]
                  :-  'text'
                  s+(of-wain:format (print-tang-to-wain (pretty-file:pf !<(noun q.r.u.riot))))
              ==
          ==
          `0
      ==
  ==
::
::  +fine-read: answer resources/read with a remote scry result,
::  converted with the marks of the matching local desk (or the local
::  agent's desk), else %base
++  fine-read
  |=  [our=@p now=@da eyre-id=@ta rpc-id=json uri=@t =spar:ames =page]
  ^-  card
  =/  pax=(pole knot)  path.spar
  =/  =desk
    %^  local-desk  our  now
    ?+  pax  %base
      [%c %x case=@ desk=@ *]  desk.pax
    ::
        [%g %x case=@ dude=@ *]
      =/  pre=path  /(scot %p our)/[dude.pax]/(scot %da now)/$
      ?.  .^(? %gu pre)
        %base
      .^(desk %gd pre)
    ==
  %:  read-card
      our
      eyre-id
      rpc-id
      uri
      |=(@da [[our desk da+now] page])
      |=  =tang
      %-  internal:error:rpc
      :+  rpc-id
        (of-wain:format (print-tang-to-wain tang))
      %-  some
      %-  pairs:enjs:format
      :~  ['uri' s+uri]
          ['mark' s+p.page]
          ['desk' s+desk]
      ==
  ==
::
++  simple-response
  |=  [eyre-id=@ta status=@ud headers=(list [key=@t value=@t])]
  ^-  (list card)
  %+  give-simple-payload:app:server
    eyre-id
  ^-  simple-payload:http
  [[status headers] ~]
::
++  send-event
  |=  [eyre-id=@ta =json]
  ^-  (list card)
  %+  give-simple-payload:app:server
    eyre-id
  ^-  simple-payload:http
  :-  :-  200
      :~  ['content-type' 'application/json']
          ['cache-control' 'no-cache']
          ['MCP-Protocol-Version' mcp-protocol-version]
      ==
    %-  some
    %-  as-octt:mimes:html
    (trip (en:json:html json))
::
++  sse-data
  |=  =json
  ^-  octs
  %-  as-octt:mimes:html
  (trip (cat 3 'data: ' (cat 3 (en:json:html json) '\0a\0a')))
::
++  send-sse-start
  |=  eyre-id=@ta
  ^-  (list card)
  =/  response-header=response-header:http
    :-  200
    :~  ['content-type' 'text/event-stream']
        ['cache-control' 'no-cache']
        ['connection' 'keep-alive']
        ['x-accel-buffering' 'no']
        ['MCP-Protocol-Version' mcp-protocol-version]
    ==
  :~  :*  %give  %fact  ~[/http-response/[eyre-id]]
          [%http-response-header !>(response-header)]
      ==
      :*  %give  %fact  ~[/http-response/[eyre-id]]
          [%http-response-data !>(`(as-octt:mimes:html ":\0a\0a"))]
      ==
  ==
::
++  send-sse-json
  |=  [eyre-id=@ta =json]
  ^-  (list card)
  :~  :*  %give  %fact  ~[/http-response/[eyre-id]]
          [%http-response-data !>(`(sse-data json))]
      ==
  ==
::
::  +send-sse-ping: SSE comment line to keep the connection open
::
++  send-sse-ping
  |=  eyre-id=@ta
  ^-  (list card)
  :~  :*  %give  %fact  ~[/http-response/[eyre-id]]
          [%http-response-data !>(`(as-octt:mimes:html ":\0a\0a"))]
      ==
  ==
::
++  close-sse
  |=  eyre-id=@ta
  ^-  (list card)
  ~[[%give %kick ~[/http-response/[eyre-id]] ~]]
::
++  keepalive-interval  ~s20
::
++  set-keepalive
  |=  [now=@da eyre-id=@ta]
  ^-  card
  [%pass /keepalive/[eyre-id] %arvo %b %wait (add now keepalive-interval)]
::
::  +finish-response: answer a tools/call with one sse event that
::  closes the stream, or with one plain http response
++  finish-response
  |=  [eyre-id=@ta mode=@ta =json]
  ^-  (list card)
  ?.  =(%sse mode)
    (send-event eyre-id json)
  (weld (send-sse-json eyre-id json) (close-sse eyre-id))
::
::  %mcp-proxy serves tools from remote mcp servers and keeps the
::  blocklist. we read it only while it runs, so this agent works
::  with %mcp-proxy nuked or missing.
++  proxy-live
  |=  =bowl:gall
  ^-  ?
  .^(? %gu /(scot %p our.bowl)/mcp-proxy/(scot %da now.bowl)/$)
::
::  +proxy-tools: unblocked remote tools, names prefixed by server id
++  proxy-tools
  |=  =bowl:gall
  ^-  (list json)
  ?.  (proxy-live bowl)
    ~
  =/  jon=json
    .^(json %gx /(scot %p our.bowl)/mcp-proxy/(scot %da now.bowl)/tools/json)
  ?.(?=([%a *] jon) ~ p.jon)
::
::  +proxy-hidden: names of our own tools the blocklist hides
++  proxy-hidden
  |=  =bowl:gall
  ^-  (set @t)
  ?.  (proxy-live bowl)
    ~
  %.  (local-key:mcp-proxy our.bowl)
  %~  get  ju
  .^  (map server-id:mcp-proxy (set feature:mcp-proxy))
      %gx
      /(scot %p our.bowl)/mcp-proxy/(scot %da now.bowl)/blocked/mcp-proxy-blocked
  ==
::
::  +watch-proxy: follow %mcp-proxy's tool list, unless we already do
++  watch-proxy
  |=  =bowl:gall
  ^-  (list card)
  ?:  (~(has by wex.bowl) [/proxy/updates our.bowl %mcp-proxy])
    ~
  [%pass /proxy/updates %agent [our.bowl %mcp-proxy] %watch /updates]~
::
::  +remote-response: answer a forwarded tools/call. +wrap-result
::  swaps the remote's _meta for ours
++  remote-response
  |=  [our=@p rpc-id=json res=result:mcp-proxy]
  ^-  json
  ?-    -.res
      %error
    (make-response:rpc [%error rpc-id +.res])
  ::
      %result
    ?.  ?=([%o *] json.res)
      (internal:error:rpc rpc-id 'Remote MCP server sent a malformed result' ~)
    (wrap-result our rpc-id json.res ~)
  ==
::
++  broadcast-list-changed
  |=  [=bowl:gall listeners=(map @ta listener) kind=?(%tools %prompts %resources)]
  ^-  (list card:agent:gall)
  =/  method=@t
    ?-  kind
      %tools      'notifications/tools/list_changed'
      %prompts    'notifications/prompts/list_changed'
      %resources  'notifications/resources/list_changed'
    ==
  %-  zing
  %+  murn
    ~(tap by listeners)
  |=  [eyre-id=@ta l=listener]
  ^-  (unit (list card:agent:gall))
  ?.  ?-  kind
        %tools      tools.l
        %prompts    prompts.l
        %resources  resources.l
      ==
    ~
  =/  live=?
    %+  lien
      ~(tap by sup.bowl)
    |=  [=duct =ship pat=path]
    =(pat /http-response/[eyre-id])
  ?.  live
    ~
  %-  some
  %+  send-sse-json
    eyre-id
  ^-  json
  %-  pairs:enjs:format
  :~  ['jsonrpc' s+'2.0']
      ['method' s+method]
      :-  'params'
      %-  frond:enjs:format
      :-  '_meta'
      (frond:enjs:format 'io.modelcontextprotocol/subscriptionId' sub-id.l)
  ==
::
::  +json-response: respond with status code and JSON body
::    Used for endpoints that must return JSON (e.g. OAuth discovery
::    stubs at /.well-known/*) so MCP clients that probe per spec do
::    not choke trying to parse Eyre's HTML fallback as JSON.
::
++  json-response
  |=  [eyre-id=@ta status=@ud =json]
  ^-  (list card)
  %+  give-simple-payload:app:server
    eyre-id
  ^-  simple-payload:http
  :-  :-  status
      :~  ['content-type' 'application/json']
          ['cache-control' 'no-cache']
          ['MCP-Protocol-Version' mcp-protocol-version]
      ==
    %-  some
    %-  as-octt:mimes:html
    (trip (en:json:html json))
::
+$  card  card:agent:gall
::
::  a live subscriptions/listen stream keyed by eyre-id; sub-id is
::  the raw json-rpc id of the listen request, echoed as the
::  subscription id on every notification
+$  listener
  $:  sub-id=json
      tools=?
      prompts=?
      resources=?
  ==
::
::  +install-defaults: add or update the /fil defaults and rebuild
::  their .known entries. the /~ runes make this agent rebuild and
::  reload whenever /fil changes, so a file added there is installed
::  and known, and a file deleted there is uninstalled and forgotten
++  install-defaults
  |=  $:  old=state-3
          =desk
          tools=(list tool:mcp)
          prompts=(list prompt:mcp)
          resources=(list resource:mcp)
          templates=(list template:resource:mcp)
      ==
  ^-  state-3
  =/  defaults=known:mcp  (default-known desk)
  ::  labels of the defaults whose /fil file is gone
  =/  gone=(jug kind:known:mcp @t)
    %+  roll
      ~(tap by known.old)
    |=  $:  [=key:known:mcp loc=location:known:mcp]
            gone=(jug kind:known:mcp @t)
        ==
    ?.  &(?=(%clay -.loc) =(desk desk.key) !(~(has by defaults) key))
      gone
    (~(put ju gone) kind.key label.key)
  %=  old
    known      %.  defaults
               %~  uni  by
               %-  malt
               %+  skip
                 ~(tap by known.old)
               |=  [=key:known:mcp loc=location:known:mcp]
               &(?=(%clay -.loc) =(desk desk.key))
    tools      %:  merge-features
                   tools
                   tools.old
                   (~(get ju gone) %tool)
                   |=(t=tool:mcp name.t)
               ==
    prompts    %:  merge-features
                   prompts
                   prompts.old
                   (~(get ju gone) %prompt)
                   |=(p=prompt:mcp name.p)
               ==
    resources  %:  merge-features
                   resources
                   resources.old
                   (~(get ju gone) %resource)
                   |=(r=resource:mcp uri.r)
               ==
    templates  %:  merge-features
                   templates
                   templates.old
                   (~(get ju gone) %resource-template)
                   |=(t=template:resource:mcp name.t)
               ==
  ==
::
::  +load-changed-cards: per-class list_changed notifications for the
::  classes whose feature set differs between .old and .new
::
++  load-changed-cards
  |=  [=bowl:gall old=state-3 new=state-3]
  ^-  (list card)
  %-  zing
  ^-  (list (list card))
  :~  ?:  =(tools.old tools.new)
        ~
      (broadcast-list-changed bowl listeners.old %tools)
    ::
      ?:  =(prompts.old prompts.new)
        ~
      (broadcast-list-changed bowl listeners.old %prompts)
    ::
      ?:  ?&  =(resources.old resources.new)
              =(templates.old templates.new)
          ==
        ~
      (broadcast-list-changed bowl listeners.old %resources)
  ==
+$  versioned-state
  $%  state-0
      state-1
      state-2
      state-3
  ==
+$  state-0
  $:  %0
      tools=(set tool:mcp)
      prompts=(set prompt:mcp)
      resources=(set resource:mcp)
      templates=(set template:resource:mcp)
      sse-sessions=(map @ta @t)
  ==
+$  state-1
  $:  %1
      tools=(set tool:mcp)
      prompts=(set prompt:mcp)
      resources=(set resource:mcp)
      templates=(set template:resource:mcp)
      sse-sessions=(map @ta @t)
      aqua=state:aq
      dojo=state:dj
  ==
+$  state-2
  $:  %2
      tools=(set tool:mcp)
      prompts=(set prompt:mcp)
      resources=(set resource:mcp)
      templates=(set template:resource:mcp)
      listeners=(map @ta listener)
      aqua=state:aq
      dojo=state:dj
  ==
+$  state-3
  $:  %3
      tools=(set tool:mcp)
      prompts=(set prompt:mcp)
      resources=(set resource:mcp)
      templates=(set template:resource:mcp)
      =known:mcp
      listeners=(map @ta listener)
      aqua=state:aq
      dojo=state:dj
  ==
::
::  support aqua workflows, persist dojo sessions
++  state-0-to-1
  |=  old=state-0
  ^-  state-1
  :*  %1
      tools.old
      prompts.old
      resources.old
      templates.old
      sse-sessions.old
      *state:aq
      *state:dj
  ==
::
::  MCP 2025-11-25 to 2026-07-28
::    remove .sse-sessions: sessionId deprecated by MCP
::    add .listeners: subscriptionId added by MCP
++  state-1-to-2
  |=  old=state-1
  ^-  state-2
  :*  %2
      tools.old
      prompts.old
      resources.old
      templates.old
      ~
      aqua.old
      dojo.old
  ==
::
::  add .known; +install-defaults fills in the
::  defaults and +on-load starts discovery for the rest
++  state-2-to-3
  |=  old=state-2
  ^-  state-3
  :*  %3
      tools.old
      prompts.old
      resources.old
      templates.old
      ~
      listeners.old
      aqua.old
      dojo.old
  ==
::
::  +kind-path: where an agent offers features of a kind
++  kind-path
  |=  =kind:known:mcp
  ^-  path
  ?-  kind
    %tool               /mcp/tools
    %prompt             /mcp/prompts
    %resource           /mcp/resources
    %resource-template  /mcp/templates
  ==
::
::  +labels: the keys of the installed features of a kind
++  labels
  |=  [=kind:known:mcp state=state-3]
  ^-  (set @t)
  ?-  kind
    %tool               (~(run in tools.state) |=(t=tool:mcp name.t))
    %prompt             (~(run in prompts.state) |=(p=prompt:mcp name.p))
    %resource           (~(run in resources.state) |=(r=resource:mcp uri.r))
    %resource-template  (~(run in templates.state) |=(t=template:resource:mcp name.t))
  ==
::
::  +default-known: known entries for the defaults in our /fil
++  default-known
  |=  =desk
  ^-  known:mcp
  %-  ~(gas by *known:mcp)
  ;:  weld
    %:  clay-entries  desk  %tool  /fil/mcp/tools
      (~(run by fil-tools) |=(t=tool:mcp name.t))
    ==
    %:  clay-entries  desk  %prompt  /fil/mcp/prompts
      (~(run by fil-prompts) |=(p=prompt:mcp name.p))
    ==
    %:  clay-entries  desk  %resource  /fil/mcp/resources/beam
      (~(run by fil-res-beam) |=(r=resource:mcp uri.r))
    ==
    %:  clay-entries  desk  %resource  /fil/mcp/resources/scry
      (~(run by fil-res-scry) |=(r=resource:mcp uri.r))
    ==
    %:  clay-entries  desk  %resource  /fil/mcp/resources/urbit-docs
      (~(run by fil-res-docs) |=(r=resource:mcp uri.r))
    ==
    %:  clay-entries  desk  %resource-template  /fil/mcp/templates/scry
      (~(run by fil-tpl-scry) |=(t=template:resource:mcp name.t))
    ==
    %:  clay-entries  desk  %resource-template  /fil/mcp/templates/fine
      (~(run by fil-tpl-fine) |=(t=template:resource:mcp name.t))
    ==
  ==
::
::  +clay-entries: known entries for the defaults in one /fil
::  directory, given each file's label
++  clay-entries
  |=  [=desk =kind:known:mcp dir=path labels=(map knot @t)]
  ^-  (list [key:known:mcp location:known:mcp])
  %+  turn
    ~(tap by labels)
  |=  [file=knot label=@t]
  [[desk kind label] [%clay (weld dir /[file]/hoon)]]
::
::  +peek-entries: known entries for features an agent offers
++  peek-entries
  |=  [=desk =kind:known:mcp =dude:gall labels=(list @t)]
  ^-  (list [key:known:mcp location:known:mcp])
  %+  turn
    labels
  |=  label=@t
  [[desk kind label] [%peek dude (kind-path kind)]]
::
::  +built-in-clashes: the labels a built-in of this kind
::  already holds; an import must not shadow a built-in
++  built-in-clashes
  |=  [=desk =known:mcp =kind:known:mcp labels=(list @t)]
  ^-  (list @t)
  %+  skim
    labels
  |=  label=@t
  ?=([~ %clay *] (~(get by known) [desk kind label]))
::
::  +fetch: build or scry the feature a known entry points to;
::  crash if it is gone
++  fetch
  |*  [=bowl:gall =key:known:mcp loc=location:known:mcp mol=mold label=gate]
  ^-  mol
  ?-    -.loc
      %clay
    !<(mol .^(vase %ca (en-beam [our.bowl desk.key da+now.bowl] path.loc)))
  ::
      %peek
    =/  got=(list mol)
      %+  skim
        .^  (list mol)
            %gx
            %+  weld
              /(scot %p our.bowl)/[dude.loc]/(scot %da now.bowl)
            (snoc path.loc %noun)
        ==
      |=(f=mol =(label.key (label f)))
    ?~  got
      ~|(mcp-known-feature-gone+key !!)
    i.got
  ==
::
::  +watch-tire: subscribe to clay desks updates.
++  watch-tire
  ^-  (list card)
  ~[[%pass /known/tire %arvo %c %tire `~]]
::
::  +discover-features: ask each running agent on .desk for the
::  features it offers, of every kind; +on-arvo records and installs
::  the new ones. an agent without them crashes the scry, and +mule
::  cannot catch a failed scry, so each ask runs in its own thread.
::  %base and %landscape offer no features, and our own desk's are the
::  defaults, already known from clay
++  discover-features
  |=  [=bowl:gall =desk]
  ^-  (list card)
  ?:  |(?=(?(%base %landscape) desk) =(q.byk.bowl desk))
    ~
  %-  zing
  %+  turn
    ~(tap in .^((set [dude:gall ?]) %ge /(scot %p our.bowl)/[desk]/(scot %da now.bowl)/$))
  |=  [=dude:gall live=?]
  ^-  (list card)
  ?.  live
    ~
  %+  turn
    `(list kind:known:mcp)`~[%tool %prompt %resource %resource-template]
  |=  =kind:known:mcp
  ^-  card
  =/  pax=path  (weld /gx/[dude] (snoc (kind-path kind) %noun))
  :*  %pass  /known/discover/[desk]/[dude]/[kind]
      %arvo  %k  %lard  q.byk.bowl
      =/  m  (strand:spider ,vase)
      ^-  form:m
      ?-    kind
          %tool
        ;<  got=(list tool:mcp)  bind:m  (scry:io (list tool:mcp) pax)
        (pure:m !>((turn got |=(t=tool:mcp name.t))))
      ::
          %prompt
        ;<  got=(list prompt:mcp)  bind:m  (scry:io (list prompt:mcp) pax)
        (pure:m !>((turn got |=(p=prompt:mcp name.p))))
      ::
          %resource
        ;<  got=(list resource:mcp)  bind:m  (scry:io (list resource:mcp) pax)
        (pure:m !>((turn got |=(r=resource:mcp uri.r))))
      ::
          %resource-template
        ;<  got=(list template:resource:mcp)  bind:m
          (scry:io (list template:resource:mcp) pax)
        (pure:m !>((turn got |=(t=template:resource:mcp name.t))))
      ==
  ==
::
::  +dojo-drop: stop a held dojo session's
::  work, leave it, and kick its watchers
++  dojo-drop
  |=  [our=@p ses=@ta]
  ^-  (list card)
  :~  :*  %pass  /dojo/[ses]  %agent  [our %dojo]  %poke  %sole-action
          !>(`sole-action:sole`[[our (dojo-ses:dj ses)] %clr ~])
      ==
      [%pass /dojo/[ses] %agent [our %dojo] %leave ~]
      [%give %kick ~[/dojo/[ses]] ~]
  ==
::
::  +aqua-cleanup: stop and unsubscribe from one managed run;
::  the shared %aqua agent and its virtual ships stay up
++  aqua-cleanup
  |=  [our=@p id=@ta tid=@ta stop=?]
  ^-  (list card)
  %+  weld
    ^-  (list card)
    ?:  stop
      ~[[%pass /aqua/[id]/stop %agent [our %spider] %poke %spider-stop !>([tid |])]]
    ~
  ^-  (list card)
  :~  [%pass /aqua/[id]/result %agent [our %spider] %leave ~]
      [%pass /aqua/[id]/effects %agent [our %aqua] %leave ~]
  ==
::
::  +aqua-drain: mark a run %finishing and wake one tick from now
++  aqua-drain
  |=  [=bowl:gall aqua=state:aq id=@ta result=status:aq error=(unit @t)]
  ^-  (quip card state:aq)
  =/  r=run:aq
    (begin-finish:aq (~(got by runs.aqua) id) now.bowl error)
  :_  aqua(runs (~(put by runs.aqua) id r))
  ::  one logical tick in the future forces a new host kernel event.
  ::  poke acks can overtake pending facts in the current event's
  ::  worklist; an external behn wake cannot. no guest events or
  ::  quiet-period timer.
  :~  :*  %pass  /aqua-drain/[id]/(drain-branch:aq result)
          %arvo  %b  %wait  +(now.bowl)
      ==
  ==
::
::  +aqua-finish: record a run's final status and clean up after it
++  aqua-finish
  |=  $:  =bowl:gall
          aqua=state:aq
          id=@ta
          result=status:aq
          error=(unit @t)
          stop=?
      ==
  ^-  (quip card state:aq)
  :-  (aqua-cleanup our.bowl id tid:(~(got by runs.aqua) id) stop)
  (complete:aq aqua id now.bowl result error)
--
::
%-  agent:dbug
^-  agent:gall
=|  state-3
=*  state  -
%+  verb  |
|_  =bowl:gall
+*  this               .
    def                ~(. (default-agent this %|) bowl)
    default-tools      ~(val by fil-tools)
    default-prompts    ~(val by fil-prompts)
    default-templates  (weld ~(val by fil-tpl-scry) ~(val by fil-tpl-fine))
    default-resources  :(weld ~(val by fil-res-beam) ~(val by fil-res-scry) ~(val by fil-res-docs))
::
++  on-agent
  |=  [=(pole knot) =sign:agent:gall]
  ^-  (quip card _this)
  ?+    pole  (on-agent:def `wire`pole sign)
  ::
  ::  %mcp-proxy's tool list changed, went away or came back
      [%proxy %updates ~]
    ?+    -.sign  `this
        %fact
      ?.  =(%mcp-proxy-update p.cage.sign)
        `this
      =/  upd=update:mcp-proxy  !<(update:mcp-proxy q.cage.sign)
      ?.  ?=(%tools-changed -.upd)
        `this
      [(broadcast-list-changed bowl listeners %tools) this]
    ::
    ::  a nack means the proxy hasn't started yet; try again soon
        %watch-ack
      ?^  p.sign
        :_  this
        [%pass /proxy/retry %arvo %b %wait (add now.bowl ~s10)]~
      [(broadcast-list-changed bowl listeners %tools) this]
    ::
        %kick
      :_  this
      (weld (watch-proxy bowl) (broadcast-list-changed bowl listeners %tools))
    ==
  ::
  ::  the result of a tools/call forwarded to %mcp-proxy
      [%response %remote eyre-id=@ta rpc-id=@ta mode=@ta ~]
    =/  rpc-id=json  (cue-wire-id rpc-id.pole)
    ?+    -.sign  `this
        %fact
      ?.  =(%mcp-proxy-update p.cage.sign)
        `this
      =/  upd=update:mcp-proxy  !<(update:mcp-proxy q.cage.sign)
      ?.  ?=(%tool-result -.upd)
        `this
      :_  this
      %^  finish-response  eyre-id.pole  mode.pole
      (remote-response our.bowl rpc-id result.upd)
    ::
        %watch-ack
      ?~  p.sign
        `this
      :_  this
      %^  finish-response  eyre-id.pole  mode.pole
      (internal:error:rpc rpc-id 'Remote MCP proxy refused the call' ~)
    ::
    ::  the proxy kicks us once it has sent the result; a kick from
    ::  a proxy that is no longer running means it died mid-call
        %kick
      ?:  (proxy-live bowl)
        `this
      :_  this
      %^  finish-response  eyre-id.pole  mode.pole
      (internal:error:rpc rpc-id 'Remote MCP proxy stopped during the call' ~)
    ==
  ::
      [%remote-call eyre-id=@ta rpc-id=@ta mode=@ta ~]
    ?.  ?=(%poke-ack -.sign)
      `this
    ?~  p.sign
      `this
    :_  this
    %+  weld
      %^  finish-response  eyre-id.pole  mode.pole
      %^  params:error:rpc  (cue-wire-id rpc-id.pole)
        'Remote tool call rejected'
      `(frond:enjs:format 'error' s+(crip (zing (turn u.p.sign |=(=tank ~(ram re tank))))))
    ^-  (list card)
    :~  :*  %pass   /response/remote/[eyre-id.pole]/[rpc-id.pole]/[mode.pole]
            %agent  [our.bowl %mcp-proxy]
            %leave  ~
        ==
    ==
  ::
  ::  relay a held dojo session to the threads watching it
      [%dojo ses=@ta ~]
    ?-    -.sign
        %fact
      ?.  =(%sole-effect p.cage.sign)
        `this
      =/  got=(unit session:dj)  (~(get by dojo) ses.pole)
      ?~  got
        `this
      =/  new=(unit session:dj)
        (observe:dj u.got !<(sole-effect:sole q.cage.sign))
      ::  our clock has lost step with dojo's and cannot recover
      ?~  new
        %-  (slog leaf+"mcp: dojo session {(trip ses.pole)} lost sync; dropped" ~)
        :-  (dojo-drop our.bowl ses.pole)
        this(dojo (~(del by dojo) ses.pole))
      :-  [%give %fact ~[/dojo/[ses.pole]] cage.sign]~
      this(dojo (~(put by dojo) ses.pole u.new))
    ::
    ::  a rejected edit means our clock is wrong for good
        %poke-ack
      ?:  |(?=(~ p.sign) !(~(has by dojo) ses.pole))
        `this
      :-  (dojo-drop our.bowl ses.pole)
      this(dojo (~(del by dojo) ses.pole))
    ::
        %watch-ack
      ?~  p.sign
        `this
      :-  [%give %kick ~[/dojo/[ses.pole]] ~]~
      this(dojo (~(del by dojo) ses.pole))
    ::
        %kick
      :-  [%give %kick ~[/dojo/[ses.pole]] ~]~
      this(dojo (~(del by dojo) ses.pole))
    ==
  ::
      [%aqua id=@ta branch=@ta ~]
    =/  got=(unit run:aq)  (~(get by runs.aqua) id.pole)
    ?~  got
      `this
    =/  r=run:aq  u.got
    ?:  (terminal:aq status.r)
      `this
    =^  cards  aqua
      ^-  (quip card state:aq)
      ?-    -.sign
          %watch-ack
        ?^  p.sign
          (aqua-finish bowl aqua id.pole %failed `'subscription rejected' &)
        ?.  =(%result branch.pole)
          `aqua
        ?:  ?=(?(%cancelling %finishing) status.r)
          `aqua
        =.  r  r(status %running, updated now.bowl)
        `aqua(runs (~(put by runs.aqua) id.pole r))
      ::
          %poke-ack
        ?~  p.sign
          `aqua
        (aqua-finish bowl aqua id.pole %failed `'Spider rejected operation' &)
      ::
          %kick
        ?:  &(=(%result branch.pole) =(%finishing status.r))
          `aqua
        ?:  =(%cancelling status.r)
          (aqua-finish bowl aqua id.pole %cancelled ~ |)
        %:  aqua-finish
            bowl
            aqua
            id.pole
            %failed
            `'subscription closed unexpectedly'
            &
        ==
      ::
          %fact
        ?:  =(%effects branch.pole)
          ?.  =(%aqua-effect p.cage.sign)
            `aqua
          ::  decode the envelope first; runtime-specific tags are opaque
          =.  r  (observe:aq r now.bowl +.q.cage.sign)
          `aqua(runs (~(put by runs.aqua) id.pole r))
        ?.  =(%result branch.pole)
          `aqua
        ?:  =(%finishing status.r)
          `aqua
        ?+    p.cage.sign  `aqua
            %thread-done
          %:  aqua-drain
              bowl
              aqua
              id.pole
              ?:(=(%cancelling status.r) %cancelled %completed)
              ~
          ==
        ::
            %thread-fail
          ?:  =(%cancelling status.r)
            (aqua-drain bowl aqua id.pole %cancelled ~)
          =+  !<([term=@tas =tang] q.cage.sign)
          ::  never render a potentially enormous error tang here
          %:  aqua-drain
              bowl
              aqua
              id.pole
              %failed
              `(crip "Spider failure: %{(trip (end [3 128] term))}; tang omitted for brevity")
          ==
        ==
      ==
    [cards this]
  ==
::
++  on-leave
  |=  =path
  ^-  (quip card _this)
  ?.  ?=([%http-response @ ~] path)
    `this
  `this(listeners (~(del by listeners) i.t.path))
::
++  on-fail   on-fail:def
++  on-save
  ^-  vase
  !>(state)
::
++  on-load
  |=  =vase
  ^-  (quip card _this)
  =/  old  !<(versioned-state vase)
  ::  Rebind /mcp on every load, not just on-init. An upgrade or a
  ::  nuke+revive runs on-load only, and without this card the main
  ::  endpoint 404s while /oauth and /.well-known keep working — the
  ::  agent looks healthy in +vats and serves nothing.
  =/  mcp-card=card
    :*  %pass  /eyre/connect
        %arvo  %e  %connect
        [`/mcp dap.bowl]
    ==
  =/  oauth-card=card
    :*  %pass  /eyre/connect/oauth
        %arvo  %e  %connect
        [[~ ~['oauth']] dap.bowl]
    ==
  =/  well-known-card=card
    :*  %pass  /eyre/connect/well-known
        %arvo  %e  %connect
        [[~ ~['.well-known']] dap.bowl]
    ==
  =/  migrated=state-3
    ?-  -.old
      %3  old
      %2  (state-2-to-3 old)
      %1  (state-2-to-3 (state-1-to-2 old))
      %0  (state-2-to-3 (state-1-to-2 (state-0-to-1 old)))
    ==
  ::  a reload orphans the active run's thread; stop and close it
  =^  cleanup=(list card)  aqua.migrated
    ?~  active.aqua.migrated
      `aqua.migrated
    %:  aqua-finish
        bowl
        aqua.migrated
        u.active.aqua.migrated
        %interrupted
        `'agent reloaded; managed thread stopped'
        &
    ==
  =/  new=state-3
    %:  install-defaults
        migrated
        q.byk.bowl
        default-tools
        default-prompts
        default-resources
        default-templates
    ==
  :_  this(state new)
  ;:  weld
    ^-  (list card)
    :~  mcp-card
        oauth-card
        well-known-card
    ==
    (watch-proxy bowl)
    ?:  ?=(%3 -.old)  ~
    watch-tire
    cleanup
    (load-changed-cards bowl migrated new)
  ==
::
++  on-init
  ^-  (quip card _this)
  :_  %=  this
        state  %-  install-defaults
               :*  state
                   q.byk.bowl
                   default-tools
                   default-prompts
                   default-resources
                   default-templates
               ==
      ==
  :~  :*  %pass  /eyre/connect
          %arvo  %e  %connect
          [`/mcp dap.bowl]
      ==
      ::  Bind /.well-known so we can stub OAuth discovery endpoints.
      ::  MCP clients probe these per the draft auth spec; without a
      ::  binding Eyre redirects to /apps/landscape/ (HTML), and the
      ::  client errors trying to parse HTML as JSON.
      ::
      :*  %pass  /eyre/connect/well-known
          %arvo  %e  %connect
          [[~ ~['.well-known']] dap.bowl]
      ==
      ::  Bind /oauth so DCR/authorize/token probes from MCP clients
      ::  get a clean RFC 6749 JSON error rather than Eyre's HTML
      ::  login fallback. Without this the Claude Code /mcp dialog's
      ::  OAuth flow disconnects the session even when cookie auth
      ::  is configured.
      ::
      :*  %pass  /eyre/connect/oauth
          %arvo  %e  %connect
          [[~ ~['oauth']] dap.bowl]
      ==
      ::  follow %mcp-proxy for remote tool list changes
      ::
      :*  %pass   /proxy/updates
          %agent  [our.bowl %mcp-proxy]
          %watch  /updates
      ==
  ==
::
++  on-poke
  |=  [=mark =vase]
  ^-  (quip card _this)
  |^  ?+  mark
        (on-poke:def mark vase)
          ::  dojo/* tool threads send lines to, and close,
          ::  the dojo sessions this agent holds
          %mcp-dojo
        ?>  =(src our):bowl
        =/  act=action:dj  !<(action:dj vase)
        ?-    -.act
            %close
          :-  (dojo-drop our.bowl ses.act)
          this(dojo (~(del by dojo) ses.act))
        ::
            %clear
          ?>  (~(has by dojo) ses.act)
          :_  this
          :~  :*  %pass  /dojo/[ses.act]  %agent  [our.bowl %dojo]  %poke
                  %sole-action
                  !>(`sole-action:sole`[[our.bowl (dojo-ses:dj ses.act)] %clr ~])
              ==
          ==
        ::
            %input
          =/  old=session:dj  (~(got by dojo) ses.act)
          ?>  ready.old
          =^  cal=sole-change:sole  old  (input:dj old now.bowl txt.act)
          =/  id=sole-id:sole  [our.bowl (dojo-ses:dj ses.act)]
          :_  this(dojo (~(put by dojo) ses.act old))
          :~  :*  %pass  /dojo/[ses.act]  %agent  [our.bowl %dojo]
                  %poke  %sole-action  !>(`sole-action:sole`[id %det cal])
              ==
              :*  %pass  /dojo/[ses.act]  %agent  [our.bowl %dojo]
                  %poke  %sole-action  !>(`sole-action:sole`[id %ret ~])
              ==
          ==
        ==
      ::
          ::  the aqua/* tool threads return at once, so this agent
          ::  holds each run's subscriptions and captured effects
          %mcp-aqua
        ?>  =(src our):bowl
        =/  act=action:aq  !<(action:aq vase)
        ?-    -.act
            %start
          ?>  ?=(~ active.aqua)
          ?>  !(~(has by runs.aqua) id.act)
          ?>  &((lte (met 3 id.act) 128) (lte (met 3 desk.act) 128) (lte (met 3 term.act) 128))
          ?>  (lte (lent effects.act) 16)
          ?>  (levy effects.act |=(e=@tas (matches-effect:aq supported-effects:aq e)))
          =/  kept=state:aq  (retain:aq aqua)
          =/  tid=@ta  (cat 3 'mcp-aqua-' id.act)
          =/  r=run:aq
            [id.act tid desk.act term.act %starting now.bowl now.bowl 0 0 0 ~ ~ effects.act 0 ~]
          :_  this(aqua kept(runs (~(put by runs.kept) id.act r), active `id.act))
          :~  [%pass /aqua/[id.act]/effects %agent [our.bowl %aqua] %watch /effect]
              [%pass /aqua/[id.act]/result %agent [our.bowl %spider] %watch /thread-result/[tid]]
              :*  %pass  /aqua/[id.act]/start  %agent  [our.bowl %spider]  %poke
                  %spider-start  !>([~ `tid [our.bowl desk.act da+now.bowl] term.act arg.act])
              ==
          ==
        ::
            %cancel
          =/  r=run:aq  (~(got by runs.aqua) id.act)
          ?:  |((terminal:aq status.r) ?=(?(%cancelling %finishing) status.r))  `this
          =/  pending=run:aq  r
          =.  pending  pending(status %cancelling, updated now.bowl)
          :_  this(aqua aqua(runs (~(put by runs.aqua) id.act pending)))
          ~[[%pass /aqua/[id.act]/stop %agent [our.bowl %spider] %poke %spider-stop !>([tid.r |])]]
        ::
            %release
          =/  r=run:aq  (~(got by runs.aqua) id.act)
          ?>  (terminal:aq status.r)
          `this(aqua aqua(runs (~(del by runs.aqua) id.act)))
        ==
      ::
          %handle-http-request
        (handle-req !<([@ta inbound-request:eyre] vase))
      ::
          ?(%import-tools %import-prompts %import-resources %import-templates)
        ?>  =(src our):bowl
        ::  the import-mcp-* tools poke with an agent, not a desk
        =/  dude=@t  !<(@t vase)
        =/  dek=desk
          .^(desk %gd /(scot %p our.bowl)/[dude]/(scot %da now.bowl)/$)
        =/  kind=?(%tools %prompts %resources)
          ?-  mark
            %import-tools      %tools
            %import-prompts    %prompts
            %import-resources  %resources
            %import-templates  %resources
          ==
        :-  (broadcast-list-changed bowl listeners kind)
        ?-    mark
            %import-tools
          =/  imported=(list tool:mcp)
            .^  (list tool:mcp)
                %gx
                /(scot %p our.bowl)/[dude]/(scot %da now.bowl)/mcp/tools/noun
            ==
          =/  labels=(list @t)  (turn imported |=(t=tool:mcp name.t))
          =/  clash=(list @t)
            (built-in-clashes q.byk.bowl known %tool labels)
          ?^  clash
            ~|(mcp-import-shadows-built-in+clash !!)
          %=  this
            known   %-  ~(gas by known)
                    %:  peek-entries  dek  %tool  dude
                      labels
                    ==
            tools   %-  silt
                    %+  weld
                      imported
                    %+  murn
                      ~(tap in tools)
                    |=  old=tool:mcp
                    ^-  (unit tool:mcp)
                    ?:  %+  lien
                          imported
                        |=  new=tool:mcp
                        =(name.new name.old)
                      ~
                    `old
          ==
        ::
            %import-prompts
          =/  imported=(list prompt:mcp)
            .^  (list prompt:mcp)
                %gx
                /(scot %p our.bowl)/[dude]/(scot %da now.bowl)/mcp/prompts/noun
            ==
          =/  labels=(list @t)  (turn imported |=(p=prompt:mcp name.p))
          =/  clash=(list @t)
            (built-in-clashes q.byk.bowl known %prompt labels)
          ?^  clash
            ~|(mcp-import-shadows-built-in+clash !!)
          %=  this
            known    %-  ~(gas by known)
                     %:  peek-entries  dek  %prompt  dude
                       labels
                     ==
            prompts  %-  silt
                     %+  weld
                       imported
                     %+  murn
                       ~(tap in prompts)
                     |=  old=prompt:mcp
                     ^-  (unit prompt:mcp)
                     ?:  %+  lien
                           imported
                         |=  new=prompt:mcp
                         =(name.new name.old)
                         ~
                       `old
          ==
        ::
            %import-templates
          =/  imported=(list template:resource:mcp)
            .^  (list template:resource:mcp)
                %gx
                /(scot %p our.bowl)/[dude]/(scot %da now.bowl)/mcp/templates/noun
            ==
          =/  labels=(list @t)  (turn imported |=(t=template:resource:mcp name.t))
          =/  clash=(list @t)
            (built-in-clashes q.byk.bowl known %resource-template labels)
          ?^  clash
            ~|(mcp-import-shadows-built-in+clash !!)
          %=  this
            known      %-  ~(gas by known)
                       %:  peek-entries  dek  %resource-template  dude
                         labels
                       ==
            templates  %-  silt
                       %+  weld
                         imported
                       %+  murn
                         ~(tap in templates)
                       |=  old=template:resource:mcp
                       ^-  (unit template:resource:mcp)
                       ?:  %+  lien
                             imported
                           |=  new=template:resource:mcp
                           =(name.new name.old)
                         ~
                       `old
          ==
        ::
            %import-resources
          =/  imported=(list resource:mcp)
            .^  (list resource:mcp)
                %gx
                /(scot %p our.bowl)/[dude]/(scot %da now.bowl)/mcp/resources/noun
            ==
          =/  labels=(list @t)  (turn imported |=(r=resource:mcp uri.r))
          =/  clash=(list @t)
            (built-in-clashes q.byk.bowl known %resource labels)
          ?^  clash
            ~|(mcp-import-shadows-built-in+clash !!)
          %=  this
            known      %-  ~(gas by known)
                       %:  peek-entries  dek  %resource  dude
                         labels
                       ==
            resources  %-  silt
                       %+  weld
                         imported
                       %+  murn
                         ~(tap in resources)
                       |=  old=resource:mcp
                       ^-  (unit resource:mcp)
                       ?:  %+  lien
                             imported
                           |=  new=resource:mcp
                           =(uri.new uri.old)
                         ~
                       `old
          ==
        ==
      ::
      ::  JSON poke
          %mcp-action
        =/  act=action:mcp  !<(action:mcp vase)
        ?-  -.act
          %install-known    (on-poke %install-known !>(key.act))
          %delete-tool      (on-poke %delete-tool !>(name.act))
          %delete-prompt    (on-poke %delete-prompt !>(name.act))
          %delete-resource  (on-poke %delete-resource !>(uri.act))
          %delete-template  (on-poke %delete-template !>(name.act))
        ==
      ::
      ::  reinstall a known feature from where we first found it
          %install-known
        ?>  =(src our):bowl
        =/  =key:known:mcp  !<(key:known:mcp vase)
        =/  loc=location:known:mcp
          ~|  mcp-unknown-feature+key
          (~(got by known) key)
        ?-    kind.key
            %tool
          %+  on-poke
            %add-tool
          !>((fetch bowl key loc tool:mcp |=(t=tool:mcp name.t)))
        ::
            %prompt
          %+  on-poke
            %add-prompt
          !>((fetch bowl key loc prompt:mcp |=(p=prompt:mcp name.p)))
        ::
            %resource
          %+  on-poke
            %add-resource
          !>((fetch bowl key loc resource:mcp |=(r=resource:mcp uri.r)))
        ::
            %resource-template
          %+  on-poke
            %add-template
          !>((fetch bowl key loc template:resource:mcp |=(t=template:resource:mcp name.t)))
        ==
      ::
          ?(%add-tool %add-prompt %add-resource %add-template)
        ?>  =(src our):bowl
        =/  kind=?(%tools %prompts %resources)
          ?-  mark
            %add-tool      %tools
            %add-prompt    %prompts
            %add-resource  %resources
            %add-template  %resources
          ==
        ::  An add that leaves the feature set as it was (for instance
        ::  the install-features thread re-importing an unchanged file
        ::  on load) is not a list change; skip the broadcast for it.
        ::
        =/  changed=?
          ?-  mark
            %add-tool      !(~(has in tools) !<(tool:mcp vase))
            %add-prompt    !(~(has in prompts) !<(prompt:mcp vase))
            %add-resource  !(~(has in resources) !<(resource:mcp vase))
            %add-template  !(~(has in templates) !<(template:resource:mcp vase))
          ==
        :-  ?.  changed
              ~
            (broadcast-list-changed bowl listeners kind)
        ?-  mark
          %add-tool
            =/  new=tool:mcp  !<(tool:mcp vase)
            %=  this
              tools   %-  silt
                      :-  new
                      %+  murn
                        ~(tap in tools)
                      |=  old=tool:mcp
                      ^-  (unit tool:mcp)
                      ?:  =(name.new name.old)
                        ~
                      `old
            ==
          %add-prompt
            =/  new=prompt:mcp  !<(prompt:mcp vase)
            %=  this
              prompts  %-  silt
                       :-  new
                       %+  murn
                         ~(tap in prompts)
                       |=  old=prompt:mcp
                       ^-  (unit prompt:mcp)
                       ?:  =(name.new name.old)
                         ~
                       `old
            ==
          %add-resource
            =/  new=resource:mcp  !<(resource:mcp vase)
            %=  this
              resources  %-  silt
                         :-  new
                         %+  murn
                           ~(tap in resources)
                         |=  old=resource:mcp
                         ^-  (unit resource:mcp)
                         ?:  =(uri.new uri.old)
                           ~
                           `old
            ==
          %add-template
            =/  new=template:resource:mcp  !<(template:resource:mcp vase)
            %=  this
              templates  %-  silt
                         :-  new
                         %+  murn
                           ~(tap in templates)
                         |=  old=template:resource:mcp
                         ^-  (unit template:resource:mcp)
                         ?:  =(name.new name.old)
                           ~
                           `old
            ==
        ==
      ::
      ::  delete the feature with the key the add pokes replace on:
      ::  a resource's uri, or the name of a tool, prompt or template
          ?(%delete-tool %delete-prompt %delete-resource %delete-template)
        ?>  =(src our):bowl
        =/  key=@t  !<(@t vase)
        =/  new=state-3
          ?-    mark
              %delete-tool
            %=  state
              tools  %-  silt
                     %+  skip
                       ~(tap in tools)
                     |=(old=tool:mcp =(key name.old))
            ==
          ::
              %delete-prompt
            %=  state
              prompts  %-  silt
                       %+  skip
                         ~(tap in prompts)
                       |=(old=prompt:mcp =(key name.old))
            ==
          ::
              %delete-resource
            %=  state
              resources  %-  silt
                         %+  skip
                           ~(tap in resources)
                         |=(old=resource:mcp =(key uri.old))
            ==
          ::
              %delete-template
            %=  state
              templates  %-  silt
                         %+  skip
                           ~(tap in templates)
                         |=(old=template:resource:mcp =(key name.old))
            ==
          ==
        ::  deleting a feature we do not have is not a list change
        :_  this(state new)
        ?:  =(state new)
          ~
        %^  broadcast-list-changed  bowl  listeners
        ?-  mark
          %delete-tool      %tools
          %delete-prompt    %prompts
          %delete-resource  %resources
          %delete-template  %resources
        ==
      ==
  ++  handle-req
    |=  [eyre-id=@ta req=inbound-request:eyre]
    ^-  (quip card _this)
    ::  OAuth discovery probes from MCP clients land here via the
    ::  /.well-known binding. We don't speak OAuth; auth is by
    ::  Cookie or session header per Eyre. Return RFC 9728 protected-
    ::  resource metadata with no authorization servers, signalling
    ::  to the client that it should proceed with the auth scheme
    ::  it already has (rather than triggering an OAuth handshake
    ::  that ends in Eyre's HTML login fallback).
    ::
    =/  url-tape=tape  (trip url.request.req)
    =/  host=@t
      =/  h=(unit @t)
        (get-header:http 'host' header-list.request.req)
      ?~(h 'localhost' u.h)
    ::
    ::  Reject browser origins that do not correspond to the local
    ::  endpoint or our EAuth URL.
    =/  local=?  (loopback-authority (trip host))
    =/  origin=(unit @t)
      (get-header:http 'origin' header-list.request.req)
    =/  origin-allowed=?
      ?~  origin
        .y
      ?:  local
        (loopback-origin u.origin)
      =/  eauth=(unit @t)
        .^  (unit @t)
            %ex
            /(scot %p our.bowl)//(scot %da now.bowl)/eauth/url
        ==
      ?~  eauth
        .n
      =(u.origin u.eauth)
    ?.  origin-allowed
      [(simple-response eyre-id 403 ~) this]
    =/  base=@t  (rap 3 'http://' host ~)
    ::  RFC 9728 protected-resource metadata at the spec'd path.
    ::  Empty authorization_servers + bearer_methods=header tells
    ::  the client to use the auth header it already has.
    ::
    ?:  =("/.well-known/oauth-protected-resource" url-tape)
      =/  meta=json
        %-  pairs:enjs:format
        :~  ['resource' s+(cat 3 base '/mcp')]
            ['authorization_servers' a+~]
            ['bearer_methods_supported' a+~[s+'header']]
        ==
      :_  this
      (json-response eyre-id 200 meta)
    ::  RFC 8414 authorization-server metadata. We don't actually
    ::  speak OAuth, but a Zod-valid stub keeps the client out of
    ::  parse-error territory; the OAuth flow itself fails cleanly
    ::  at the /oauth/* endpoints below.
    ::
    ?:  =("/.well-known/oauth-authorization-server" url-tape)
      =/  meta=json
        %-  pairs:enjs:format
        :~  ['issuer' s+base]
            ['authorization_endpoint' s+(cat 3 base '/oauth/authorize')]
            ['token_endpoint' s+(cat 3 base '/oauth/token')]
            ['registration_endpoint' s+(cat 3 base '/oauth/register')]
            ['response_types_supported' a+~[s+'code']]
            ['grant_types_supported' a+~[s+'authorization_code']]
            ['code_challenge_methods_supported' a+~[s+'S256']]
            ['token_endpoint_auth_methods_supported' a+~[s+'none']]
        ==
      :_  this
      (json-response eyre-id 200 meta)
    ::  Any other /.well-known/* probe gets a JSON 404.
    ::
    ?:  ?&  (gte (lent url-tape) 12)
            =("/.well-known" (scag 12 url-tape))
        ==
      :_  this
      (json-response eyre-id 404 (pairs:enjs:format ~[['error' s+'not found']]))
    ::  OAuth endpoint stubs. We don't speak OAuth; auth is via the
    ::  Cookie/header configured on the MCP client. Returning a
    ::  proper RFC 6749 JSON error keeps clients (e.g. Claude Code's
    ::  /mcp dialog) from choking on Eyre's HTML login fallback.
    ::
    ?:  ?&  (gte (lent url-tape) 6)
            =("/oauth" (scag 6 url-tape))
        ==
      =/  err=json
        %-  pairs:enjs:format
        :~  ['error' s+'unsupported_response_type']
            ['error_description' s+'this server does not implement OAuth']
        ==
      :_  this
      (json-response eyre-id 400 err)
    ?.  authenticated.req
      :_  this
      (send-event eyre-id (internal:error:rpc ~ 'Authentication required' ~))
    ?+  method.request.req
      [(simple-response eyre-id 405 ~[['allow' 'POST']]) this]
    ::
        %'POST'
      =/  accept=(unit @t)
        (get-header:http 'accept' header-list.request.req)
      ?~  accept
        :_  this
        %:  json-response
            eyre-id
            400
            (pairs:enjs:format ~[['error' s+'Missing Accept header']])
        ==
      ?.  ?=(^ (find "application/json" (trip u.accept)))
        :_  this
        %:  json-response
            eyre-id
            406
            (pairs:enjs:format ~[['error' s+'Accept must include application/json']])
        ==
      =/  content-type=(unit @t)
        (get-header:http 'content-type' header-list.request.req)
      ?+  content-type
        [(simple-response eyre-id 415 ~[['MCP-Protocol-Version' mcp-protocol-version]]) this]
      ::
          ?([~ %'application/json'] [~ %'application/json; charset=utf-8'])
        =/  parsed=(unit json)
          (de:json:html q:(need body.request.req))
        ?~  parsed
          [(simple-response eyre-id 400 ~) this]
        %.  u.parsed
        |=  jon=json
        =/  method=(unit json)  (~(get jo:jut jon) /method)
        =/  id=(unit json)      (~(get jo:jut jon) /id)
        ?~  id
          ::
          ::  a message with no id is a notification, or a response to a
          ::  request we sent. both eras accept these with 202 and no body
          :_  this
          ?:  ?|  ?=([~ %s *] method)
                  ?=(^ (~(get jo:jut jon) /result))
                  ?=(^ (~(get jo:jut jon) /error))
              ==
            (simple-response eyre-id 202 ~)
          (json-response eyre-id 400 (request:error:rpc ~ 'Missing JSON RPC request ID' ~))
        ?.  ?=(?([%n *] [%s *]) u.id)
          :_  this
          (json-response eyre-id 400 (request:error:rpc ~ 'Invalid JSON RPC request ID' ~))
        ?.  ?=([~ %s *] method)
          :_  this
          (json-response eyre-id 400 (request:error:rpc u.id 'Missing or invalid method' ~))
        ::
        ::  MCP 2026-07-28 requests come with their protocol version
        =/  header-version=(unit @t)
          (get-header:http 'mcp-protocol-version' header-list.request.req)
        =/  invalid=(unit json)
          ?:  ?|  ?=(~ header-version)
                  =(%'2025-11-25' u.header-version)
                  =(%'2025-06-18' u.header-version)
                  =(%'2025-03-26' u.header-version)
                  =(%'2024-11-05' u.header-version)
              ==
            ~
          ?.  =(mcp-protocol-version u.header-version)
            `(version:error:rpc u.id u.header-version supported-versions)
          =/  meta=(map @t json)
            =/  params=(unit json)  (~(get jo:jut jon) /params)
            ?.  ?=([~ %o *] params)  ~
            =/  m=(unit json)  (~(get by p.u.params) '_meta')
            ?.  ?=([~ %o *] m)  ~
            p.u.m
          =/  meta-version=(unit @t)
            =/  v=(unit json)
              (~(get by meta) 'io.modelcontextprotocol/protocolVersion')
            ?.  ?=([~ %s *] v)  ~
            `p.u.v
          ?~  meta-version
            :-  ~
            %:  params:error:rpc
                u.id
                'Missing io.modelcontextprotocol/protocolVersion in _meta'
                ~
            ==
          ?.  =(u.header-version u.meta-version)
            `(header:error:rpc u.id 'MCP-Protocol-Version header does not match _meta' ~)
          =/  header-method=(unit @t)
            (get-header:http 'mcp-method' header-list.request.req)
          ?~  header-method
            `(header:error:rpc u.id 'Missing Mcp-Method header' ~)
          ?.  =(u.header-method p.u.method)
            `(header:error:rpc u.id 'Mcp-Method header does not match method' ~)
          ?.  (~(has by meta) 'io.modelcontextprotocol/clientCapabilities')
            :-  ~
            %:  params:error:rpc
                u.id
                'Missing io.modelcontextprotocol/clientCapabilities in _meta'
                ~
            ==
          ::  tools/call, prompts/get and resources/read must also
          ::  name their target in the mcp-name header
          ?:  ?&  ?=(?(%'tools/call' %'prompts/get' %'resources/read') p.u.method)
                  =/  want-name=(unit @t)
                    ?:  =(%'resources/read' p.u.method)
                      (~(deg jo:jut jon) /params/uri so:dejs:format)
                    (~(deg jo:jut jon) /params/name so:dejs:format)
                  =/  header-name=(unit @t)
                    (get-header:http 'mcp-name' header-list.request.req)
                  ?|  ?=(~ header-name)
                      ?!  .=  want-name
                          =/  t=tape  (trip (need header-name))
                          ?.  ?&  (gte (lent t) 11)
                                  =("=?base64?" (scag 9 t))
                                  =("?=" (slag (sub (lent t) 2) t))
                              ==
                            header-name
                          =/  dec
                            (de:base64:mimes:html (crip (swag [9 (sub (lent t) 11)] t)))
                          ?~  dec
                            header-name
                          `q.u.dec
                  ==
              ==
            `(header:error:rpc u.id 'Mcp-Name header missing or does not match request body' ~)
          ~
        ?^  invalid
          :_  this
          (json-response eyre-id 400 u.invalid)
        ?+  method
          :_  this
          (json-response eyre-id 404 (method:error:rpc u.id 'Method not found' ~))
        ::
        ::  legacy 2025-11-25 handshake
            [~ [%s %'initialize']]
          =/  requested=(unit @t)
            (~(deg jo:jut jon) /params/'protocolVersion' so:dejs:format)
          =/  negotiated=@t
            ?:  ?&  ?=(^ requested)
                    ?=(^ (find ~[(need requested)] supported-versions))
                ==
              (need requested)
            %'2025-11-25'
          :_  this
          %+  send-event  eyre-id
          %-  result:rpc
          :-  u.id
          %-  pairs:enjs:format
          :~  ['protocolVersion' s+negotiated]
              :-  'capabilities'
              %-  pairs:enjs:format
              :~  ['tools' (frond:enjs:format 'listChanged' b+&)]
                  ['prompts' (frond:enjs:format 'listChanged' b+&)]
                  :-  'resources'
                  %-  pairs:enjs:format
                  :~  ['subscribe' b+|]
                      ['listChanged' b+&]
                  ==
              ==
              ['serverInfo' (server-info-json our.bowl)]
          ==
        ::
            [~ [%s %'ping']]
          ::  pre-2026 keepalive
          :_  this
          (send-event eyre-id (result:rpc u.id o+~))
        ::
            [~ [%s %'server/discover']]
          :_  this
          %+  send-event  eyre-id
          %-  wrap-result
          :^  our.bowl  u.id
            %-  pairs:enjs:format
            :~  ['supportedVersions' a+(turn supported-versions |=(v=@t s+v))]
                :-  'capabilities'
                %-  pairs:enjs:format
                :~  ['tools' (frond:enjs:format 'listChanged' b+&)]
                    ['prompts' (frond:enjs:format 'listChanged' b+&)]
                    ['resources' (frond:enjs:format 'listChanged' b+&)]
                ==
            ==
          `cache-ttl-discover
        ::
            [~ [%s %'subscriptions/listen']]
          ::  a long-lived sse stream of opted-in change
          ::  notifications; the client cancels by closing it
          ?.  ?=(^ (find "text/event-stream" (trip u.accept)))
            :_  this
            %^  json-response  eyre-id  406
            (request:error:rpc u.id 'Accept must include text/event-stream' ~)
          =/  l=listener
            :*  u.id
                %+  fall
                  (~(deg jo:jut jon) /params/notifications/'toolsListChanged' bo:dejs:format)
                |
                %+  fall
                  (~(deg jo:jut jon) /params/notifications/'promptsListChanged' bo:dejs:format)
                |
                %+  fall
                  (~(deg jo:jut jon) /params/notifications/'resourcesListChanged' bo:dejs:format)
                |
            ==
          ::  the ack grants the subset we support; resource
          ::  subscriptions are declined by omission
          =/  ack=json
            %-  pairs:enjs:format
            :~  ['jsonrpc' s+'2.0']
                ['method' s+'notifications/subscriptions/acknowledged']
                :-  'params'
                %-  pairs:enjs:format
                :~  :-  '_meta'
                    (frond:enjs:format 'io.modelcontextprotocol/subscriptionId' u.id)
                    :-  'notifications'
                    %-  pairs:enjs:format
                    %+  murn
                      :~  ['toolsListChanged' tools.l]
                          ['promptsListChanged' prompts.l]
                          ['resourcesListChanged' resources.l]
                      ==
                    |=  [k=@t v=?]
                    ^-  (unit [@t json])
                    ?.(v ~ `[k b+&])
                ==
            ==
          :_  this(listeners (~(put by listeners) eyre-id l))
          ;:  weld
            (send-sse-start eyre-id)
            (send-sse-json eyre-id ack)
            ~[(set-keepalive now.bowl eyre-id)]
          ==
        ::
            [~ [%s %'tools/list']]
          ::  hide our blocked tools, then append %mcp-proxy's remote
          ::  ones; a remote tool with a local tool's name loses
          =/  hidden=(set @t)  (proxy-hidden bowl)
          =/  names=(set @t)  (~(run in tools) |=(t=tool:mcp name.t))
          =/  listed=json
            %-  tools-to-json
            (skip ~(tap in tools) |=(t=tool:mcp (~(has in hidden) name.t)))
          ?>  ?=([%o *] listed)
          =/  remote=(list json)
            %+  skip  (proxy-tools bowl)
            |=  tool=json
            =/  name=(unit json)  (~(get jo:jut tool) /name)
            ?.  ?=([~ %s *] name)
              &
            ?.  (~(has in names) p.u.name)
              |
            %.  &
            (slog leaf+"mcp: remote tool {(trip p.u.name)} shadowed by a local tool" ~)
          =/  local=(list json)
            =/  got=(unit json)  (~(get by p.listed) 'tools')
            ?.(?=([~ %a *] got) ~ p.u.got)
          :_  this
          %+  send-event  eyre-id
          %-  wrap-result
          :^  our.bowl  u.id
            o+(~(put by p.listed) 'tools' a+(weld local remote))
          `cache-ttl-lists
        ::
            [~ [%s %'resources/list']]
          :_  this
          %+  send-event  eyre-id
          %-  wrap-result
          :^  our.bowl  u.id
            (resources-to-json ~(tap in resources))
          `cache-ttl-lists
        ::
            [~ [%s %'resources/templates/list']]
          :_  this
          %+  send-event  eyre-id
          %-  wrap-result
          :^  our.bowl  u.id
            (templates-to-json ~(tap in templates))
          `cache-ttl-lists
        ::
            [~ [%s %'prompts/list']]
          :_  this
          %+  send-event  eyre-id
          %-  wrap-result
          :^  our.bowl  u.id
            (prompts-to-json ~(tap in prompts))
          `cache-ttl-lists
        ::
            [~ [%s %'resources/read']]
          =/  rpc-wire-id=@ta  (scot %uw (jam u.id))
          =/  uri=(unit @t)
            (~(deg jo:jut jon) /params/uri so:dejs:format)
          ?~  uri
            :_  this
            (send-event eyre-id (params:error:rpc u.id 'Missing or invalid resource URI' ~))
          =/  scheme=cord
            %-  crip
            %-  head
            %.  (trip u.uri)
            |=  =tape
            ^-  (list ^tape)
            =|  res=(list ^tape)
            |-
            ?~  tape
              (flop res)
            =/  off  (find "://" tape)
            ?~  off
              (flop [`^tape`tape `(list ^tape)`res])
            %=  $
              res   [(scag `@ud`(need off) `^tape`tape) res]
              tape  (slag +(`@ud`(need off)) `^tape`tape)
            ==
          ?+  scheme
            :_  this
            %:  send-event
                eyre-id
                %:  request:error:rpc
                    u.id
                    'Scheme not supported for URI'
                    `(frond:enjs:format %uri s+u.uri)
            ==  ==
          ::
              %'beam'
            =/  parsed-beam=(unit beam)
              (parse:beam-uri byk.bowl u.uri)
            ?~  parsed-beam
              :_  this
              %:  send-event
                  eyre-id
                  %:  request:error:rpc
                      u.id
                      'Invalid beam'
                      `(frond:enjs:format %uri s+u.uri)
              ==  ==
            :_  this
            :~  :*  %pass
                    /response/resource/beam/[eyre-id]/[rpc-wire-id]/[u.uri]
                    %arvo
                    %c
                    %warp
                    :*  p.u.parsed-beam
                        q.u.parsed-beam
                        ~
                        %sing  %x
                        r.u.parsed-beam
                        s.u.parsed-beam
                    ==
            ==  ==
          ::
              ?(%'http' %'https')
            :_  this
            :~  :*  %pass
                    /response/resource/http/[eyre-id]/[rpc-wire-id]/[u.uri]
                    %arvo
                    %i
                    [%request [%'GET' u.uri ~ ~] *outbound-config:iris]
            ==  ==
          ::
              %'scry'
            =/  parsed-scry-uri=(unit path)
              (parse:scry-uri u.uri)
            ?~  parsed-scry-uri
              :_  this
              %+  send-event
                eyre-id
              %:  request:error:rpc
                  u.id
                  'Invalid scry URI'
                  `(frond:enjs:format %uri s+u.uri)
              ==
            =/  care-segment=@t  (head u.parsed-scry-uri)
            =/  scry-path=path  (slag 1 u.parsed-scry-uri)
            =/  vane=@t  (cut 3 [0 1] care-segment)
            =/  care=@t  (cut 3 [1 1] care-segment)
            ?+    vane
                :_  this
                %+  send-event
                  eyre-id
                %:  params:error:rpc
                    u.id
                    'Unknown or unsupported vane'
                    `(frond:enjs:format %vane s+vane)
                ==
            ::
                %g
              ?+    care
                  :_  this
                  %+  send-event
                    eyre-id
                  %:  params:error:rpc
                      u.id
                      'Unsupported Gall scry care'
                      `(frond:enjs:format %care s+care)
                  ==
              ::
                  ?(%d %e %u)
                ?.  =(1 (lent scry-path))
                  :_  this
                  %+  send-event
                    eyre-id
                  %:  params:error:rpc
                      u.id
                      'Gall vane scry URI must contain exactly one agent or desk'
                      `(frond:enjs:format %uri s+u.uri)
                  ==
                =/  scry-result
                  %-  mule
                  |.
                    =/  gall-care
                      ?-  care
                        %d  %gd
                        %e  %ge
                        %u  %gu
                      ==
                    .^  *
                        gall-care
                        /(scot %p our.bowl)/[(head scry-path)]/(scot %da now.bowl)/$
                    ==
                ?>  ?=([? p=*] scry-result)
                ?.  -.scry-result
                  :_  this
                  (send-event eyre-id (internal:error:rpc u.id (crip (print-tang-to-wain (tang p.scry-result))) ~))
                =/  result-text=@t
                  ?-  care
                    %d
                  (en:json:html [%s (scot %tas ;;(desk p.scry-result))])
                    %e
                  =/  apps=(set [=dude:gall live=?])
                    ;;((set [=dude:gall live=?]) p.scry-result)
                  %-  en:json:html
                  :-  %a
                  %+  turn
                    ~(tap in apps)
                  |=  [=dude:gall live=?]
                  %-  pairs:enjs:format
                  :~  ['agent' s+(scot %tas dude)]
                      ['running' b+live]
                  ==
                    %u
                  ?:  ;;(? p.scry-result)
                    'true'
                  'false'
                  ==
                :_  this
                %:  send-event
                    eyre-id
                    %-  wrap-result
                    :^  our.bowl  u.id
                      %-  pairs:enjs:format
                      :~  :-  'contents'
                          :-  %a
                          :~  %-  pairs:enjs:format
                              :~  ['uri' s+u.uri]
                                  ['mimeType' s+'application/json']
                                  ['text' s+result-text]
                              ==
                          ==
                      ==
                    `0
                ==
              ::
                  %x
                ::  a thread reads the scry and converts its mark to
                ::  %mime with the marks in the agent's desk
                :_  this
                :_  ~
                %:  read-card
                    our.bowl
                    eyre-id
                    u.id
                    u.uri
                    |=  now=@da
                    =/  prefix=path
                      /(scot %p our.bowl)/[(head scry-path)]/(scot %da now)
                    :-  [our.bowl .^(desk %gd (snoc prefix %$)) da+now]
                    :-  (slav %tas (rear scry-path))
                    .^(* %gx (welp prefix (slag 1 scry-path)))
                    |=  =tang
                    %:  internal:error:rpc
                        u.id
                        (of-wain:format (print-tang-to-wain tang))
                        `(frond:enjs:format %uri s+u.uri)
                    ==
                ==
              ==
            ::
                %c
              =/  clay-scry-path=path
                ?:  ?&  =(%w care)
                        =(1 (lent scry-path))
                    ==
                  (weld scry-path /[(scot %da now.bowl)])
                scry-path
              ?+    care
                  :_  this
                  %+  send-event
                    eyre-id
                  %:  params:error:rpc
                      u.id
                      'Unsupported Clay scry care'
                      `(frond:enjs:format %care s+care)
                  ==
              ::
                  %d
                ?.  =(0 (lent scry-path))
                  :_  this
                  %+  send-event
                    eyre-id
                  %:  params:error:rpc
                      u.id
                      'Clay list-desks scry URI must not contain a path'
                      `(frond:enjs:format %uri s+u.uri)
                  ==
                =/  scry-result
                  %-  mule
                  |.
                    .^  *
                        %cd
                        /(scot %p our.bowl)//(scot %da now.bowl)
                    ==
                ?>  ?=([? p=*] scry-result)
                ?.  -.scry-result
                  :_  this
                  (send-event eyre-id (internal:error:rpc u.id (crip (print-tang-to-wain (tang p.scry-result))) ~))
                =/  result-text=@t
                  %-  en:json:html
                  :-  %a
                  %+  turn
                    ~(tap in ;;((set desk) p.scry-result))
                  |=  =desk
                  [%s (scot %tas desk)]
                :_  this
                %:  send-event
                    eyre-id
                    %-  wrap-result
                    :^  our.bowl  u.id
                      %-  pairs:enjs:format
                      :~  :-  'contents'
                          :-  %a
                          :~  %-  pairs:enjs:format
                              :~  ['uri' s+u.uri]
                                  ['mimeType' s+'application/json']
                                  ['text' s+result-text]
                              ==
                          ==
                      ==
                    `0
                ==
              ::
                  ?(%p %t %u %w %z)
                =/  parsed-beam=(unit beam)
                  (de-beam (welp /(scot %p our.bowl) clay-scry-path))
                ?~  parsed-beam
                  :_  this
                  %+  send-event
                    eyre-id
                  %:  request:error:rpc
                      u.id
                      'Invalid Clay scry path'
                      `(frond:enjs:format %uri s+u.uri)
                  ==
                =/  clay-care=care:clay
                  ?-  care
                    %p  %p
                    %t  %t
                    %u  %u
                    %w  %w
                    %z  %z
                  ==
                :_  this
                :~  :*  %pass
                        /response/resource/scry/clay/[care]/[eyre-id]/[rpc-wire-id]/[u.uri]
                        %arvo
                        %c
                        %warp
                        :*  p.u.parsed-beam
                            q.u.parsed-beam
                            ~
                            %sing  clay-care
                            r.u.parsed-beam
                            s.u.parsed-beam
                        ==
                ==  ==
              ::
                  %x
                =/  parsed-beam=(unit beam)
                  (de-beam (welp /(scot %p our.bowl) clay-scry-path))
                ?~  parsed-beam
                  :_  this
                  %+  send-event
                    eyre-id
                  %:  request:error:rpc
                      u.id
                      'Invalid Clay scry path'
                      `(frond:enjs:format %uri s+u.uri)
                  ==
                :_  this
                :~  :*  %pass
                        /response/resource/scry/clay/x/[eyre-id]/[rpc-wire-id]/[u.uri]
                        %arvo
                        %c
                        %warp
                        :*  p.u.parsed-beam
                            q.u.parsed-beam
                            ~
                            %sing  %x
                            r.u.parsed-beam
                            s.u.parsed-beam
                        ==
                ==  ==
              ==
            ==
          ::
              %'fine'
            ::  Try the public namespace first.  +parse:fine-uri normalizes
            ::  fine://.../g/x/revision/agent//1/path to the spar Ames expects.
            ::  A null result is retried as a two-party encrypted %chum
            ::  request in +on-arvo.
            =/  parsed-fine=(unit spar:ames)
              (parse:fine-uri u.uri)
            ?~  parsed-fine
              :_  this
              (send-event eyre-id (request:error:rpc u.id (crip "Invalid fine URI {<u.uri>}") ~))
            :_  this
            :~  :*  %pass
                    /response/resource/fine/keen/[eyre-id]/[rpc-wire-id]/[u.uri]
                    %arvo  %a  %keen  ~
                    u.parsed-fine
            ==  ==
          ==
        ::
            [~ [%s %'prompts/get']]
          =/  prompt-name=(unit @t)
            (~(deg jo:jut jon) /params/name so:dejs:format)
          ?~  prompt-name
            :_  this
            (send-event eyre-id (params:error:rpc u.id 'Missing or invalid prompt name' ~))
          =/  prompt-results
            %+  murn
              ~(tap in prompts)
            |=  =prompt:mcp
            ^-  (unit prompt:mcp)
            ?.  =(name.prompt u.prompt-name)
              ~
            `prompt
          ?~  prompt-results
            :_  this
            %+  send-event
              eyre-id
            %:  method:error:rpc
                u.id
                'Prompt not found'
                `(frond:enjs:format %name s+u.prompt-name)
            ==
          ?:  (gth 1 (lent prompt-results))
            :_  this
            %+  send-event
              eyre-id
            %:  internal:error:rpc
                u.id
                'Multiple prompts found'
                `(frond:enjs:format %name s+u.prompt-name)
            ==
          =/  =prompt:mcp  i.prompt-results
          =/  prompt-args=(map name:argument:prompt:mcp @t)
            %+  fall
              (~(deg jo:jut jon) /params/arguments (om so):dejs:format)
            *(map name:argument:prompt:mcp @t)
          :_  this
          %:  send-event
              eyre-id
              %-  wrap-result
              :^  our.bowl  u.id
                %-  pairs:enjs:format
                :~  ['description' s+desc.prompt]
                  :-  'messages'
                  %.  (messages-builder.prompt prompt-args)
                  |=  messages=(list message:prompt:mcp)
                  ^-  json
                  :-  %a
                  %+  turn
                    messages
                  |=  =message:prompt:mcp
                  ^-  json
                  %-  pairs:enjs:format
                  :~  ['role' s+role.message]
                      :-  'content'
                      %-  pairs:enjs:format
                      :~  ['type' s+type.content.message]
                          ?~  text.content.message
                            ['text' s+'']
                          ['text' s+u.text.content.message]
                      ==
                  ==
              ==
              ~
          ==
        ::
            [~ [%s %'tools/call']]
          :_  this
          =/  tool-name=(unit @t)
            (~(deg jo:jut jon) /params/name so:dejs:format)
          ?~  tool-name
            (send-event eyre-id (params:error:rpc u.id 'Missing or invalid tool name' ~))
          ::  When the client accepts SSE (the MCP streamable-HTTP spec
          ::  says it must for POST), answer with an SSE stream and ping
          ::  it on a timer so long-running tools don't lose the
          ::  connection before the result arrives.
          ::
          =/  sse=?  ?=(^ (find "text/event-stream" (trip u.accept)))
          =/  mode=@ta  ?:(sse %sse %plain)
          =/  not-found=(list card)
            %+  send-event
              eyre-id
            %:  params:error:rpc
                u.id
                'Tool not found'
                `(frond:enjs:format %name s+u.tool-name)
            ==
          =/  tool-results
            %+  murn
              ~(tap in tools)
            ::  XX placeholder name
            |=  foo=tool:mcp
            ^-  (unit tool:mcp)
            ?.  =(name.foo u.tool-name)
              ~
            `foo
          ::  not ours: forward it to %mcp-proxy if it lists the tool.
          ::  watch for the result first, then poke the call
          ?~  tool-results
            ?.  %+  lien  (proxy-tools bowl)
                |=(t=json =(`s+u.tool-name (~(get jo:jut t) /name)))
              not-found
            =/  rpc-wire-id=@ta  (scot %uw (jam u.id))
            =/  uuid=@ta  (scot %uv (sham eyre-id eny.bowl))
            =/  calls=(list card)
              :~  :*  %pass   /response/remote/[eyre-id]/[rpc-wire-id]/[mode]
                      %agent  [our.bowl %mcp-proxy]
                      %watch  /call/[uuid]
                  ==
                  :*  %pass   /remote-call/[eyre-id]/[rpc-wire-id]/[mode]
                      %agent  [our.bowl %mcp-proxy]
                      %poke   %mcp-proxy-action
                      !>  ^-  action:mcp-proxy
                      :^  %call-tool  uuid  u.tool-name
                      (~(gut jo:jut jon) /params/arguments o+~)
                  ==
              ==
            ?.  sse
              calls
            :(weld (send-sse-start eyre-id) ~[(set-keepalive now.bowl eyre-id)] calls)
          ?:  (~(has in (proxy-hidden bowl)) u.tool-name)
            not-found
          ?:  (gth 1 (lent tool-results))
            %+  send-event
              eyre-id
            %:  internal:error:rpc
                u.id
                'Multiple tools found'
                `(frond:enjs:format %name s+u.tool-name)
            ==
          =/  arguments=(unit json)  (~(get jo:jut jon) /params/arguments)
          ?~  arguments
            (send-event eyre-id (params:error:rpc u.id 'Missing arguments' ~))
          =/  args-map=(unit (map @t json))
            ?:  ?=([%o *] u.arguments)
              `p.u.arguments
            ~
          ?~  args-map
            (send-event eyre-id (params:error:rpc u.id 'Invalid arguments' ~))
          =/  parsed=(unit (map @t argument:tool:mcp))
            (parse-args:ma u.args-map)
          ?~  parsed
            (send-event eyre-id (params:error:rpc u.id 'Invalid tool arguments: numbers must be unsigned decimal integers' ~))
          ^-  (list card)
          =/  run-tool=card
            :*  %pass  /response/tool/[eyre-id]/(scot %uw (jam u.id))/[mode]
                %arvo  %k
                %lard  q.byk.bowl
                ::
                ::  a $thread-builder's product must
                ::  be a $shed:khan that produces a
                ::  $result:tool:json; typing as such
                ::  in /sur blocks kernel upgrades where
                ::  $sign-arvo changes, so we enforce
                ::  $shed:khan here and $result when we
                ::  serialize the result to JSON
                !<  shed:khan
                :-  -:!>(*shed:khan)
                %-  thread-builder.i.tool-results
                u.parsed
            ==
          ?.  sse
            ~[run-tool]
          %+  weld
            (send-sse-start eyre-id)
          ~[(set-keepalive now.bowl eyre-id) run-tool]
        ==
      ==
    ==
  --
++  on-peek
  |=  =(pole knot)
  ^-  (unit (unit cage))
  ?+  pole  (on-peek:def `path`pole)
    ::
    ::  .^((unit ?) %gx /=mcp-server=/dojo/[ses]/noun)
    ::  ~ if no such session is held, else whether it will take a line
      [%x %dojo ses=@ta ~]
    :^  ~  ~  %noun
    !>  ^-  (unit ?)
    (bind (~(get by dojo) ses.pole) |=(s=session:dj ready.s))
    ::
      [%x %aqua %read encoded=@ta ~]
    ::  Tool encodes a small query in the scry path; no query state needed.
    ?>  (lte (met 3 encoded.pole) 4.096)
    =/  q=query:aq  ;;(query:aq (cue (slav %uv encoded.pole)))
    ?>  &((lte (lent ships.q) 32) (lte (lent effects.q) 16) (lte (met 3 id.q) 128))
    ``json+!>((read-json:aq aqua q))
    ::
    ::  .^(json %gx /=mcp-server=/known/tools/json)
    ::  also /known/prompts, /known/resources and /known/templates.
    ::  every feature we know of on a desk that is not %dead,
    ::  whether installed or not
      [%x %known kind=?(%tools %prompts %resources %templates) ~]
    =/  =kind:known:mcp
      ?-  kind.pole
        %tools      %tool
        %prompts    %prompt
        %resources  %resource
        %templates  %resource-template
      ==
    =/  desks=rock:tire:clay
      .^(rock:tire:clay %cx /(scot %p our.bowl)//(scot %da now.bowl)/tire)
    =/  have=(set @t)  (labels kind state)
    :^  ~  ~  %json
    !>  ^-  json
    :-  %a
    %+  murn
      ~(tap by known)
    |=  [=key:known:mcp loc=location:known:mcp]
    ^-  (unit json)
    ?.  =(kind kind.key)
      ~
    =/  got  (~(get by desks) desk.key)
    ?:  |(?=(~ got) ?=(%dead zest.u.got))
      ~
    %-  some
    %-  pairs:enjs:format
    :~  ['desk' s+desk.key]
        ['label' s+label.key]
        ['installed' b+(~(has in have) label.key)]
        :-  'location'
        %-  pairs:enjs:format
        ?-  -.loc
          %clay  ~[['type' s+'clay'] ['path' s+(spat path.loc)]]
          %peek  ~[['type' s+'peek'] ['dude' s+dude.loc] ['path' s+(spat path.loc)]]
        ==
    ==
    ::
    ::  .^(json %gx /=mcp-server=/mcp/tools/json)
    ::  .^((list tool:mcp) %gx /=mcp-server=/mcp/tools/noun)
    ::  read tool definitions
      [%x %mcp %tools ~]
    ``mcp-tools+!>(~(tap in tools))
    ::
    ::  .^(json %gx /=mcp-server=/mcp/prompts/json)
    ::  .^((list prompt:mcp) %gx /=mcp-server=/mcp/prompts/noun)
    ::  read prompt definitions
      [%x %mcp %prompts ~]
    ``mcp-prompts+!>(~(tap in prompts))
    ::
    ::  .^(json %gx /=mcp-server=/mcp/resources/json)
    ::  .^((list resource:mcp) %gx /=mcp-server=/mcp/resource/noun)
    ::  read resource definitions
      [%x %mcp %resources ~]
    ``mcp-resources+!>(~(tap in resources))
    ::
    ::  .^(json %gx /=mcp-server=/mcp/templates/json)
    ::  .^((list template:resource:mcp) %gx /=mcp-server=/mcp/templates/noun)
    ::  read resource template definitions
      [%x %mcp %templates ~]
    ``mcp-templates+!>(~(tap in templates))
    ::
    ::  search for tools under a path (e.g. /urbit, /urbit/mcp)
    ::  .^(json %gx /=mcp-server=/mcp/tools/urbit/mcp/json)
    ::  .^((list tool:mcp) %gx /=mcp-server=/mcp/tools/urbit/mcp/noun)
      [%x %mcp %tools pax=*]
    =/  =path  pax.pole
    %-  some
    %-  some
    :-  %mcp-tools
    !>  ^-  (list tool:mcp)
    %+  murn
      ~(tap in tools)
    |=  =tool:mcp
    ^-  (unit tool:mcp)
    ?.  =(path (scag (lent path) (stab (rap 3 '/' name.tool ~))))
      ~
    `tool
  ==
++  on-arvo
  |=  [=(pole knot) =sign-arvo]
  ^-  (quip card _this)
  ?+  pole
    `this
  ::
      [%aqua-drain id=@ta branch=@tas ~]
    ?>  ?=([%behn %wake *] sign-arvo)
    =/  wake-error=(unit tang)  +>.sign-arvo
    =/  got=(unit run:aq)  (~(get by runs.aqua) id.pole)
    ?~  got
      `this
    ?.  =(%finishing status.u.got)
      `this
    =/  result=(unit status:aq)  (drain-result:aq branch.pole)
    ?~  result
      `this
    =^  cards  aqua
      ?~  wake-error
        (aqua-finish bowl aqua id.pole u.result error.u.got |)
      (aqua-finish bowl aqua id.pole %failed `'completion wake failed' &)
    [cards this]
  ::
      [%proxy %retry ~]
    ?>  ?=([%behn %wake *] sign-arvo)
    [(watch-proxy bowl) this]
  ::
      [%known %tire ~]
    ?>  ?=([%clay %tire *] sign-arvo)
    :_  this
    ?-    -.p.sign-arvo
        %&
      %-  zing
      %+  turn
        ~(tap by p.p.sign-arvo)
      |=  [=desk =zest:clay *]
      ?.  ?=(%live zest)  ~
      (discover-features bowl desk)
    ::
        %|
      =/  =wave:tire:clay  p.p.sign-arvo
      ?.  ?=([%zest * %live] wave)  ~
      ~[[%pass /known/wait/[desk.wave] %arvo %b %wait now.bowl]]
    ==
  ::
      [%known %wait desk=@ta ~]
    ?>  ?=([%behn %wake *] sign-arvo)
    [(discover-features bowl desk.pole) this]
  ::  record the installed features this agent offers; an agent
  ::  that offers none crashed its thread
  ::
      [%known %discover desk=@ta dude=@ta kind=@ta ~]
    ?>  ?=([%khan %arow *] sign-arvo)
    ?:  ?=(%| -.p.sign-arvo)
      `this
    =/  =kind:known:mcp  ;;(kind:known:mcp kind.pole)
    =/  new=(list @t)
      %+  skip  !<((list @t) q.p.p.sign-arvo)
      |=(label=@t (~(has by known) [desk.pole kind label]))
    =/  clash=(set @t)
      (silt (built-in-clashes q.byk.bowl known kind new))
    =.  new  (skip new |=(label=@t (~(has in clash) label)))
    =.  known
      %-  ~(gas by known)
      (peek-entries desk.pole kind dude.pole new)
    `this
  ::
      [%keepalive eyre-id=@ta ~]
    ?>  ?=([%behn %wake *] sign-arvo)
    ::  Ping only while the response channel is still open; once the
    ::  result is sent (or the client leaves) the subscription is gone
    ::  and the timer chain stops.
    ::
    =/  live=?
      %+  lien
        ~(tap by sup.bowl)
      |=  [=duct =ship pat=path]
      =(pat /http-response/[eyre-id.pole])
    ?.  live
      `this
    :_  this
    :-  (set-keepalive now.bowl eyre-id.pole)
    (send-sse-ping eyre-id.pole)
  ::
      [%eyre %connect ~]
    ?>  ?=([%eyre %bound *] sign-arvo)
    ?:  accepted.sign-arvo
      `this
    %-  (slog leaf/"mcp: failed to bind {<dap.bowl>} to /mcp" ~)
    `this
  ::
      [%response %tool eyre-id=@ta rpc-id=@ta mode=@ta ~]
    =/  rpc-id=json  (cue-wire-id rpc-id.pole)
    ?+  sign-arvo
      (on-arvo:def pole sign-arvo)
    ::
        [%khan %arow *]
      ?:  ?=(%.n -.p.sign-arvo)
        :_  this
        %^  finish-response  eyre-id.pole  mode.pole
        (internal:error:rpc rpc-id (crip (print-tang-to-wain tang.p.p.sign-arvo)) ~)
      ?>  ?=([%khan %arow %.y %noun *] sign-arvo)
      =/  [%khan %arow %.y %noun =vase]  sign-arvo
      =/  =response:tool:mcp  !<(response:tool:mcp vase)
        :_  this
        %^  finish-response  eyre-id.pole  mode.pole
        ?-    -.response
            %error
          %-  wrap-result
          :^  our.bowl  rpc-id
            %-  pairs:enjs:format
            %-  zing
            :~  :~  :-  'content'
                    :-  %a
                    :~  %-  pairs:enjs:format
                        :~  ['type' s+'text']
                            ['text' s+message.response]
                        ==
                    ==
                ==
                ?~  data.response
                  ~
                :~  ['structuredContent' u.data.response]
                ==
                :~  ['isError' b+.y]
                ==
            ==
          ~
        ::
            %result
          %-  wrap-result
          :^  our.bowl  rpc-id
            ?-    response
                  [%result %structured *]
                ::  structuredContent must be a JSON object or
                ::  some clients will fail silently
                ?.  ?=(%o -.json.response)
                  %-  pairs:enjs:format
                  :~  ['isError' b+.y]
                      :-  'content'
                      :-  %a
                      :~  %-  pairs:enjs:format
                          :~  ['type' s+'text']
                              :-  'text'
                              :-  %s
                              %-  en:json:html
                              %-  frond:enjs:format
                              :-  'error'
                              :-  %s
                              'structuredContent output is not a valid JSON object'
                          ==
                      ==
                  ==
                %-  pairs:enjs:format
                :~  :-  'content'
                    :-  %a
                    :~  %-  pairs:enjs:format
                        :~  ['type' s+'text']
                            ['text' s+(en:json:html json.response)]
                        ==
                    ==
                    ['structuredContent' json.response]
                    ['isError' b+.n]
                ==
              ::
                  [%result %unstructured *]
                %-  frond:enjs:format
                :-  'content'
                :-  %a
                %+  turn
                  results.response
                |=  =result:tool:mcp
                ^-  json
                ?-    -.result
                    %text
                  %-  pairs:enjs:format
                  :~  ['type' s+'text']
                      ['text' s+text.result]
                  ==
                ::
                    %audio
                  %-  pairs:enjs:format
                  :~  ['type' s+'audio']
                      ['data' s+data.result]
                      ['mimeType' s+mime.result]
                  ==
                ::
                    %resource-link
                  %-  pairs:enjs:format
                  :~  ['type' s+'resource_link']
                      ['uri' s+uri.result]
                      ['name' s+name.result]
                      ['description' s+desc.result]
                      ['mimeType' s+mime.result]
                  ==
                ::
                    %image
                  %-  pairs:enjs:format
                  ::  XX parse annotations
                  :~  ['type' s+'image']
                      ['data' s+data.result]
                      ['mimeType' s+mime.result]
                  ==
                ::
                    %resource
                  ::  XX parse annotations
                  %-  pairs:enjs:format
                  :~  ['type' s+'resource']
                      :-  'resource'
                      %-  pairs:enjs:format
                      :~  ['uri' s+uri.result]
                          ['mimeType' s+mime.result]
                          ['text' s+text.result]
                      ==
                  ==
                ::
                    %resource-blob
                  ::  XX parse annotations
                  %-  pairs:enjs:format
                  :~  ['type' s+'resource']
                      :-  'resource'
                      %-  pairs:enjs:format
                      :~  ['uri' s+uri.result]
                          ['mimeType' s+mime.result]
                          ['blob' s+blob.result]
                      ==
                  ==
                ==
              ==
          ~
        ==
      ==
  ::
      [%response %resource %mime eyre-id=@ta rpc-id=@ta ~]
    ?+  sign-arvo
      (on-arvo:def pole sign-arvo)
    ::
        [%khan %arow *]
      :_  this
      %+  send-event
        eyre-id.pole
      ?:  ?=(%.n -.p.sign-arvo)
        (internal:error:rpc (cue-wire-id rpc-id.pole) (of-wain:format (print-tang-to-wain tang.p.p.sign-arvo)) ~)
      !<(json q.p.p.sign-arvo)
    ==
  ::
      [%response %resource %beam eyre-id=@ta rpc-id=@ta uri=@t ~]
    ?+  sign-arvo
      (on-arvo:def pole sign-arvo)
      ::
        [%clay %writ *]
      =/  [%clay %writ =riot:clay]  sign-arvo
      =/  =beam  (need (parse:beam-uri byk.bowl uri.pole))
      :_  this
      (clay-read our.bowl now.bowl eyre-id.pole (cue-wire-id rpc-id.pole) uri.pole q.beam riot)
    ==
  ::
      [%response %resource %scry %clay care=@tas eyre-id=@ta rpc-id=@ta uri=@t ~]
    ?+  sign-arvo
      (on-arvo:def pole sign-arvo)
    ::
        [%clay %writ *]
      =/  [%clay %writ =riot:clay]  sign-arvo
      ?:  =(%x care.pole)
        ::  scry:// clay paths run /cx/desk/case/...
        =/  =desk  (slav %tas (snag 1 (need (parse:scry-uri uri.pole))))
        :_  this
        (clay-read our.bowl now.bowl eyre-id.pole (cue-wire-id rpc-id.pole) uri.pole desk riot)
      =/  result-text=@t
        ?~  riot
          'Failed to perform Clay scry.'
        ?+  care.pole  'Unsupported Clay scry care.'
          %p
            =/  permissions=[read=dict:clay write=dict:clay]
              !<([read=dict:clay write=dict:clay] q.r.u.riot)
            =/  dict-to-json=$-(dict:clay json)
              |=  permission=dict:clay
              %-  pairs:enjs:format
              :~  ['source' s+(spat src.permission)]
                  ['mode' s+(scot %tas mod.rul.permission)]
                  :-  'ships'
                  :-  %a
                  %+  turn
                    ~(tap in p.who.rul.permission)
                  |=  =ship
                  [%s (scot %p ship)]
                  :-  'groups'
                  :-  %a
                  %+  turn
                    ~(tap by q.who.rul.permission)
                  |=  [name=@ta ships=(set ship)]
                  %-  pairs:enjs:format
                  :~  ['name' s+name]
                      :-  'ships'
                      :-  %a
                      %+  turn
                        ~(tap in ships)
                      |=  =ship
                      [%s (scot %p ship)]
                  ==
              ==
            %-  en:json:html
            %-  pairs:enjs:format
            :~  ['read' (dict-to-json read.permissions)]
                ['write' (dict-to-json write.permissions)]
            ==
          %t
            %-  en:json:html
            :-  %a
            %+  turn
              !<((list path) q.r.u.riot)
            |=  =path
            [%s (spat path)]
          %u
            ?:  !<(? q.r.u.riot)
              'true'
            'false'
          %w
            =/  =cass:clay  !<(cass:clay q.r.u.riot)
            %-  en:json:html
            %-  pairs:enjs:format
            :~  ['revision' s+(scot %ud ud.cass)]
                ['date' s+(scot %da da.cass)]
            ==
          %z
            (en:json:html [%s (scot %uv !<(@uvI q.r.u.riot))])
        ==
      :_  this
      %:  send-event
          eyre-id.pole
          %-  wrap-result
          :^  our.bowl  (cue-wire-id rpc-id.pole)
            %-  pairs:enjs:format
            :~  :-  'contents'
                :-  %a
                :~  %-  pairs:enjs:format
                    :~  ['uri' s+uri.pole]
                        ['mimeType' s+'application/json']
                        :-  'text'
                        :-  %s
                        result-text
                    ==
                ==
            ==
          `0
      ==
    ==
  ::
      [%response %resource %http eyre-id=@ta rpc-id=@ta uri=@t ~]
    ?+  sign-arvo
      (on-arvo:def pole sign-arvo)
    ::
        [%iris %http-response *]
      =/  =client-response:iris  client-response.sign-arvo
      ?+  -.client-response
        :_  this
        (send-event eyre-id.pole (internal:error:rpc (cue-wire-id rpc-id.pole) 'Unexpected Iris response type' ~))
      ::
          %finished
        ?~  full-file.client-response
          :_  this
          (send-event eyre-id.pole (internal:error:rpc (cue-wire-id rpc-id.pole) 'Empty HTTP response body' ~))
        =/  =response-header:http  response-header.client-response
        =/  content-type=@t
          ?~  content-type-header=(get-header:http 'content-type' headers.response-header)
            'text/plain'
          u.content-type-header
        =/  body-text=@t
          (rap 3 ~[q.data.u.full-file.client-response])
        :_  this
        %:  send-event
            eyre-id.pole
            %-  wrap-result
            :^  our.bowl  (cue-wire-id rpc-id.pole)
              %-  pairs:enjs:format
              :~  :-  'contents'
                  :-  %a
                  :~  %-  pairs:enjs:format
                      :~  ['uri' s+uri.pole]
                          ['mimeType' s+content-type]
                          ['text' s+body-text]
                      ==
                  ==
              ==
            `0
        ==
      ==
    ==
  ::
      [%response %resource %fine task=?(%chum %keen) eyre-id=@ta rpc-id=@ta uri=@t ~]
    ?+  sign-arvo
      (on-arvo:def pole sign-arvo)
    ::
        [%ames %sage *]
      =/  =sage:mess:ames  sage.sign-arvo
      ?.  ?=(~ q.sage)
        :_  this
        ~[(fine-read our.bowl now.bowl eyre-id.pole (cue-wire-id rpc-id.pole) uri.pole p.sage q.sage)]
      ?-    task.pole
          %chum
        :_  this
        %+  send-event
          eyre-id.pole
        %:  internal:error:rpc
            (cue-wire-id rpc-id.pole)
            'Remote scry failed'
            `(frond:enjs:format %path s+(spat path.p.sage))
        ==
      ::
          %keen
        :_  this
        :~  :*  %pass
                /response/resource/fine/chum/[eyre-id.pole]/[rpc-id.pole]/[uri.pole]
                %arvo  %a  %chum
                p.sage
        ==  ==
      ==
    ==
  ==
++  on-watch
  |=  =(pole knot)
  ^-  (quip card _this)
  ?+    pole  (on-watch:def `path`pole)
      [%http-response eyre-id=@ta ~]
    `this
  ::
  ::  the first watch opens the dojo session; later watchers join it
      [%dojo ses=@ta ~]
    ?>  =(src our):bowl
    ?>  (valid-name:dj ses.pole)
    ?:  (~(has by dojo) ses.pole)
      `this
    =^  evicted=(list @ta)  dojo  (retain:dj dojo)
    :_  this(dojo (~(put by dojo) ses.pole [*sole-share:sole | now.bowl]))
    %+  weld
      ^-  (list card)
      (zing (turn evicted (cury dojo-drop our.bowl)))
    ^-  (list card)
    :~  :*  %pass  /dojo/[ses.pole]  %agent  [our.bowl %dojo]
            %watch  /sole/(scot %p our.bowl)/(dojo-ses:dj ses.pole)
        ==
    ==
  ==
--
