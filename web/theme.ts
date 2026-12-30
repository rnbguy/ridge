// The Carbon white and gray 100 themes supply all neutral surfaces.
const style = new CSSStyleSheet()
style.replaceSync(`
html, .cds--g100, .cds--white {
 --cds-button-primary:#c61d36;--cds-button-primary-hover:#a81830;--cds-button-primary-active:#831024;
 --cds-interactive:#c61d36;--cds-focus:#c61d36;--cds-link-primary:#b51835;--cds-link-primary-hover:#96142b;
 --ink:#b51835;--cool:#0043ce;--plum:#6929c4;
 --edge:var(--cds-border-subtle-01);--sub:var(--cds-text-secondary);--paper:var(--cds-background);--panel:var(--cds-layer-01);--code:var(--cds-text-primary);--line:var(--cds-layer-01);
 --mono:"IBM Plex Mono",monospace;--gutter:16px;--split:64%;
}
.cds--g100{color-scheme:dark;--ink:#ff8389;--cool:#78a9ff;--plum:#be95ff;--cds-interactive:var(--ink);--cds-focus:var(--ink);--cds-link-primary:var(--ink);--cds-link-primary-hover:#ffb3b8}
.cds--white{color-scheme:light}
body{display:grid;grid-template-columns:minmax(0,1fr);grid-template-rows:auto auto minmax(0,1fr) auto;height:100dvh;color:var(--code);background:var(--paper);overflow:hidden;font-family:"IBM Plex Sans",sans-serif}
[hidden]{display:none!important}
.bar,.brand,.actions,#options,.pane-head,#report,footer,[data-icon],#resultTitle,summary{display:flex;align-items:center}
.bar.cds--header{position:static;gap:8px;padding-inline:var(--gutter);color:var(--code);background:var(--paper)}
.brand{gap:8px;padding-right:16px;margin-right:8px;border-right:1px solid var(--cds-border-strong-01)}
.brand b{font-weight:600}
.examples,.cds--select{min-width:0}
.examples{width:218px}
.bar .cds--select-input{border:0;padding-right:28px;background:transparent;color:var(--code)}
.bar .cds--select-input:hover{background:var(--cds-background-hover)}
.bar .cds--select:has(#language){width:108px}
.actions,.push,#run,#stop,#reset,#json{margin-left:auto}
#share,#run,#stop,#themes button,#resultTitle{gap:8px;align-items:center}
#share,#run,#stop,#json{padding-inline:16px}
#run,#stop{flex-direction:row-reverse}
#outputTabs button{background:transparent;border:0;border-bottom:2px solid transparent;align-self:stretch;cursor:pointer}
#themes{inset:48px 0 auto auto;margin:0;padding:0;width:180px;border:0;background:var(--cds-layer-01);color:var(--code);box-shadow:0 2px 6px #0003}
#themes button,.menu-title{width:100%;color:inherit}
#themes button[aria-pressed=true]:after{content:"✓";margin-left:auto}
.menu-title,#elapsed,footer{font-size:12px;color:var(--sub)}
.menu-title{padding:12px 16px}
#options{gap:8px;padding:12px var(--gutter);border-bottom:1px solid var(--edge)}
#options label{font-size:12px;color:var(--sub)}
#options label:not(:first-child){margin-left:8px}
#options .cds--select:has(#backend){width:192px}
#options .cds--select:has(#kind){width:148px}
#prop{width:clamp(128px,22vw,330px);min-width:0;font-family:var(--mono)}
#bound{width:76px}
#run,#stop{min-width:112px}
main{min-height:0;display:grid;grid-template-columns:minmax(0,var(--split)) 6px minmax(0,1fr)}
section{display:flex;flex-direction:column;min-width:0;min-height:0;overflow:hidden}
.pane-head{border-bottom:1px solid var(--edge);gap:8px;min-height:40px;padding:4px 8px 4px 16px;flex:none;background:var(--panel);font-size:14px}
.pane-head [data-icon],footer{color:var(--sub)}
#module,#resultTitle{font-weight:600;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
#divider{cursor:col-resize;touch-action:none;display:grid;place-items:center;background:var(--panel);border-inline:1px solid var(--edge)}
#divider:after{content:"";height:32px;width:2px;background:var(--cds-border-strong-01)}
#divider:hover:after,#divider:focus-visible:after{background:var(--ink)}
#src,#scroll{flex:1;min-height:0;overflow:auto}
:is(#src,#preview) .cm-editor{height:100%;background-color:var(--paper);font-size:14px;color:var(--code)}
:is(#src,#preview) .cm-focused{outline:none}
:is(#src,#preview) .cm-scroller,pre,.value{font-family:var(--mono);line-height:1.65}
:is(#src,#preview) .cm-content{padding:12px 0;caret-color:var(--ink)}
:is(#src,#preview) .cm-line{padding:0 14px}
:is(#src,#preview) .cm-gutters{background:var(--paper);color:var(--sub);border:0;padding:0 4px 0 9px}
:is(#src,#preview) .cm-activeLine,:is(#src,#preview) .cm-activeLineGutter{background:var(--line)}
:is(#src,#preview) .cm-activeLineGutter{color:var(--ink)}
:is(#src,#preview) .cm-cursor{border-left-color:var(--ink)}
:is(#src,#preview) .cm-panels{background:var(--panel);color:var(--code)}
#resultsPane,#preview{flex:1;min-height:0;overflow:hidden}
#resultsPane{display:flex;flex-direction:column}
#report{gap:8px;flex:none;margin:16px 16px 0;padding:12px 16px;min-block-size:48px;max-inline-size:none;inline-size:auto;font-size:14px}
#report[data-state=bad] #symbol{color:var(--cds-support-error)}
#report[data-state=ok] #symbol{color:var(--cds-support-success)}
#scroll{padding:16px}
#scope{margin:0 0 8px;color:var(--sub);font-size:12px;line-height:1.4}
#lesson{margin:0 0 16px;color:var(--sub);font-size:14px}
pre,.value{font-size:13px;white-space:pre-wrap;overflow-wrap:anywhere;color:var(--code);margin:0}
summary{gap:8px;font-size:14px;cursor:pointer;min-height:40px;padding:4px 8px;list-style:none}
summary::-webkit-details-marker{display:none}
summary:hover{background:var(--cds-layer-hover-01)}
summary svg{margin-left:auto;color:var(--sub);flex:none}
details[open] summary svg{transform:rotate(180deg)}
.value{padding:4px 8px 8px 16px}
.value b{color:var(--cool)}
#trace .preview{font:12px var(--mono);color:var(--sub);overflow:hidden;white-space:nowrap;text-overflow:ellipsis;max-width:50%}
details[open] .preview{display:none}
footer{padding:6px var(--gutter);gap:8px;border-top:1px solid var(--edge)}
.warning{border-left:1px solid var(--edge);padding-left:8px}
#elapsed{white-space:nowrap}
#copy:not(#json:not([hidden]) + #copy){margin-left:auto}
#outputTabs{align-self:stretch;margin:-4px 0 -4px -16px}
#outputTabs button{width:auto;padding-inline:12px;color:var(--code);white-space:nowrap}
#outputTabs [aria-selected=true]{font-weight:600;border-color:var(--ink)}
.output,.source{container-type:inline-size}
@container(max-width:365px){#elapsed,#edited,.source .pane-head>[data-icon]{display:none}.pane-head{padding-inline:6px;gap:3px}#outputTabs button{padding-inline:7px}#outputTabs{margin-left:-6px}}
@container(max-width:248px){#json{padding-inline:4px}#outputTabs button{padding-inline:3px}.pane-head{padding-inline:4px;gap:0}#report{font-size:12px}}
body.focus main{display:block}body.focus .source{height:100%}body.focus #divider,body.focus .output{display:none}
:is(#src,#preview) .cm-selectionBackground,:is(#src,#preview) .cm-focused .cm-selectionBackground{background:color-mix(in srgb,var(--ink) 18%,transparent)}
:is(#src,#preview) .cm-content:focus{outline:none}
:is(#src,#preview) .cm-activeLineGutter{font-weight:600}
:is(#src,#preview) .cm-search button{color:inherit}

#preview .cm-content{cursor:text}
#preview .cm-activeLine,#preview .cm-activeLineGutter{background:transparent}
#preview .cm-scroller{overscroll-behavior:contain}
#options #bound:not([hidden]){font-variant-numeric:tabular-nums}
.cm-editor .ridge-type-tag{font-weight:600;color:var(--plum)}
.cm-editor .ridge-type-name{color:var(--cool)}
.cm-editor .ridge-type-field{color:var(--code)}
#outputTabs button:disabled{opacity:.6;cursor:progress}
@media(min-width:761px){#src .cm-content,#preview .cm-content{padding-bottom:32px}}
#sharing:not([open]){display:none}
#sharing[open]{visibility:visible;opacity:1;transform:none;position:fixed;inset:0;max-height:90dvh;overflow:auto;margin:auto;width:min(410px,94vw);padding:16px 16px 0;border:0;color:var(--code);background:var(--panel)}
#sharing::backdrop{background:var(--cds-overlay)}
#sharing p{font-size:14px;color:var(--sub);margin:16px 0}
#sharing>div{display:flex;margin:24px -16px 0}
#sharing button{width:50%}
@media(max-width:1000px){.tool-label{display:none}#prop{flex:1}#run,#stop{min-width:88px;padding-inline:12px}}
@media(max-width:760px){
:root{--gutter:8px}
.bar.cds--header{gap:0;padding-inline:4px}
.brand b,.brand .cds--tag,.share-label,footer,#run span,#stop span{display:none}
.brand{padding:0 4px;margin:0;border:0}
body{grid-template-rows:auto auto minmax(0,1fr)}
.examples{width:0;flex:1}
.bar .cds--select:has(#language){width:78px;flex:none}
#share{min-width:32px;padding:0;width:32px;justify-content:center}
.cds--select .cds--select-input{padding-inline:8px 24px}
.cds--select .cds--select__arrow{inset-inline-end:6px}
#options{display:grid;padding:8px;grid-template-columns:minmax(0,1fr) 80px 72px;grid-template-areas:'backend kind kind' 'prop bound run'}
#options>*{min-width:0}
#options .cds--select:has(#backend){grid-area:backend;width:100%}
#options .cds--select:has(#kind){grid-area:kind;width:100%}
#prop{grid-area:prop;width:100%}
#options:has(#bound:disabled) #prop{grid-column:1/3}
#options #bound{grid-area:bound;padding-inline:46px 2px;appearance:textfield;width:100%}
#bound::-webkit-inner-spin-button{appearance:none}
#options label[for=bound]{grid-area:bound;pointer-events:none;z-index:1;margin:0 0 0 6px}
#options :is(#run,#stop){grid-area:run;min-width:0;padding:0;width:100%;justify-content:center}
main{grid-template-columns:minmax(0,1fr);grid-template-rows:minmax(0,var(--vertical,55%)) 6px minmax(0,1fr)}
#divider{cursor:row-resize}#divider:after{height:2px;width:32px}
#scroll{padding:8px}#report{padding:6px 8px;margin:8px 8px 0;font-size:13px;min-block-size:36px}
#lesson{font-size:13px;margin-bottom:8px}
:is(#src,#preview) .cm-editor{font-size:13px}
:is(#src,#preview) .cm-line{padding:0 6px}
:is(#src,#preview) .cm-gutters{padding-left:2px}
}
@media(max-width:385px){.cds--select .cds--select-input{font-size:13px}#options{grid-template-columns:minmax(0,1fr) 72px 58px;gap:4px}}
@media(max-height:650px){#lesson{display:none}}
@media(max-height:540px){footer{display:none}body{grid-template-rows:auto auto minmax(0,1fr)}#options{padding-block:3px}}
@media(max-height:540px) and (max-width:760px) and (orientation:landscape){
main{grid-template-columns:minmax(0,var(--split)) 6px minmax(0,1fr);grid-template-rows:minmax(0,1fr)}
#divider{cursor:col-resize}#divider:after{height:32px;width:2px}
#options{display:flex}#options #bound{width:48px;padding-left:4px}#options label{display:none}#options #prop{flex:1}
}
`)
document.adoptedStyleSheets = [...document.adoptedStyleSheets, style]
