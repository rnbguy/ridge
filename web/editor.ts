import {
  StreamLanguage,
  HighlightStyle,
  syntaxHighlighting,
  bracketMatching,
} from "@codemirror/language"
import { tags } from "@lezer/highlight"
import { EditorState } from "@codemirror/state"
import {
  EditorView,
  lineNumbers,
  highlightActiveLine,
  highlightActiveLineGutter,
  keymap,
  drawSelection,
} from "@codemirror/view"
import {
  history,
  defaultKeymap,
  historyKeymap,
  indentWithTab,
} from "@codemirror/commands"
import { searchKeymap, highlightSelectionMatches } from "@codemirror/search"

function language(quint: boolean) {
  return StreamLanguage.define({
    name: quint ? "Quint" : "TLA+",
    tokenTable: {
      annotation: tags.annotation,
      typeName: tags.typeName,
      propertyName: tags.propertyName,
    },
    startState: () => ({ depth: 0, line: false, typed: false }),
    token(stream, state) {
      if (stream.sol()) {
        state.line = false
        if (!state.depth) state.typed = false
      }
      if (!quint && !state.line && stream.match("(*")) {
        state.depth++
        return "comment"
      }
      if (!quint && !state.depth && stream.match("\\*")) {
        state.line = true
        return "comment"
      }
      if (state.depth || state.line) {
        if (state.depth && stream.match("*)")) {
          if (--state.depth === 0) state.typed = false
          return "comment"
        }
        if (stream.match(/^@(?:typeAlias|type)\s*:/)) {
          state.typed = true
          return "annotation"
        }
        if (state.typed) {
          if (stream.eatSpace()) return null
          if (stream.match(";")) {
            state.typed = false
            return "operator"
          }
          if (stream.match(/^[a-zA-Z_]\w*(?=\s*:)/)) return "propertyName"
          if (stream.match(/^[a-zA-Z_]\w*/)) return "typeName"
          if (stream.match(/^(?:->|=>|<<|>>|[|=,(){}[\]:])/)) return "operator"
        }
        stream.next()
        return "comment"
      }
      if (quint && stream.match("//")) {
        stream.skipToEnd()
        return "comment"
      }
      if (
        quint &&
        stream.match(
          /^(module|action|temporal|always|eventually|def|val|pure|if|else|nondet|var|int|bool|str|Set|all|any|true|false|and|or|not|type|assume|const)\b/,
        )
      )
        return "keyword"
      if (stream.eatSpace()) return null
      if (stream.match(/^"(?:[^"\\]|\\.)*"?/)) return "string"
      if (
        stream.match(
          /^(MODULE|EXTENDS|VARIABLES?|CONSTANTS?|INSTANCE|WITH|LOCAL|LET|IN|IF|THEN|ELSE|UNCHANGED|CASE|OTHER|CHOOSE|ASSUME|THEOREM|RECURSIVE|DOMAIN|SUBSET|UNION|EXCEPT|ENABLED|TRUE|FALSE)\b/,
        )
      )
        return "keyword"
      if (stream.match(/^\d+/)) return "number"
      if (stream.match(/^[a-zA-Z_]\w*(?=\s*==)/)) return "def"
      if (stream.match(/^[\w]+/)) return "variableName"
      if (stream.match(/^(?:-{4,}|={4,})/)) return "comment"
      if (stream.match(/^\\\w+|^[-=+<>*~/#\\'|:]+/)) return "operator"
      stream.next()
      return null
    },
    languageData: {
      commentTokens: { line: "\\*", block: { open: "(*", close: "*)" } },
    },
  })
}
const colors = HighlightStyle.define([
  { tag: [tags.keyword, tags.operator], color: "var(--ink)" },
  {
    tag: tags.annotation,
    color: "var(--plum)",
    fontWeight: "600",
    class: "ridge-type-tag",
  },
  { tag: tags.typeName, color: "var(--cool)", class: "ridge-type-name" },
  { tag: tags.propertyName, color: "var(--code)", class: "ridge-type-field" },
  { tag: tags.comment, color: "var(--sub)" },
  { tag: [tags.number, tags.string], color: "var(--cool)" },
  {
    tag: tags.definition(tags.variableName),
    color: "var(--plum)",
    fontWeight: "600",
  },
])

export function createEditor(
  parent: HTMLElement,
  change: () => void,
  cursor: (line: number, col: number) => void,
  run: () => void,
  readOnly = false,
) {
  const extensions = (quint = false) => [
    language(quint),
    syntaxHighlighting(colors),
    EditorState.readOnly.of(readOnly),
    EditorView.editable.of(!readOnly),
    readOnly ? [] : history(),
    lineNumbers(),
    drawSelection(),
    highlightActiveLineGutter(),
    highlightActiveLine(),
    bracketMatching(),
    highlightSelectionMatches(),
    EditorView.lineWrapping,
    EditorView.contentAttributes.of({
      ...(readOnly
        ? { role: "textbox", "aria-readonly": "true", tabindex: "0" }
        : {}),
      "aria-label": readOnly
        ? "Generated TLA+ (read-only)"
        : quint
          ? "Quint source"
          : "TLA+ source",
      spellcheck: "false",
      autocapitalize: "off",
      autocorrect: "off",
    }),
    keymap.of(
      readOnly
        ? [...searchKeymap]
        : [
            {
              key: "Mod-Enter",
              run: () => {
                run()
                return true
              },
            },
            ...defaultKeymap,
            ...historyKeymap,
            ...searchKeymap,
            indentWithTab,
          ],
    ),
    EditorView.updateListener.of((update) => {
      if (update.docChanged) change()
      if (update.docChanged || update.selectionSet) {
        const pos = update.state.selection.main.head,
          line = update.state.doc.lineAt(pos)
        cursor(line.number, pos - line.from + 1)
      }
    }),
  ]
  const view = new EditorView({ parent, extensions: extensions() })
  return {
    load(doc: string, lang: string) {
      view.setState(
        EditorState.create({ doc, extensions: extensions(lang === "quint") }),
      )
      cursor(1, 1)
    },
    text: () => view.state.doc.toString(),
    focus: () => view.focus(),
    measure: () => view.requestMeasure(),
    selectAll: () => {
      view.focus()
      view.dispatch({ selection: { anchor: 0, head: view.state.doc.length } })
    },
  }
}
