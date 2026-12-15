pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property string expr: ""
    property string preview: ""
    property string lastOp: "replace"
    property bool hasError: false
    property bool degMode: true
    property var history: []
    property int historyLimit: 30

    property bool _configLoaded: false
    property string _pendingExpr: ""
    property bool _commitPending: false
    property int _evalGen: 0
    property int _activeGen: 0
    property bool _aborting: false
    property bool _restartAfterAbort: false

    signal buttonFlash(string token)

    function append(token) {
        const ops = ["+", "−", "-", "×", "÷", "^"]
        const isOp = ops.indexOf(token) !== -1
        const last = expr.length > 0 ? expr.slice(-1) : ""

        if (expr === "") {
            if ((isOp && token !== "−" && token !== "-") || token === "%" || token === "!" || token === ")") return
            if (token === ".") token = "0."
        } else if (isOp) {
            if (last === "(") {
                if (token !== "−" && token !== "-") return
            } else if (ops.indexOf(last) !== -1) {
                if (!((token === "−" || token === "-") && (last === "×" || last === "÷" || last === "^"))) {
                    let trimmed = expr
                    while (trimmed.length > 0 && ops.indexOf(trimmed.slice(-1)) !== -1) {
                        trimmed = trimmed.slice(0, -1)
                    }
                    if (trimmed === "" && token !== "−" && token !== "-") return
                    if (trimmed.slice(-1) === "(" && token !== "−" && token !== "-") return
                    hasError = false
                    lastOp = "backspace"
                    expr = trimmed
                }
            }
        } else if (token === ".") {
            const numMatch = expr.match(/[0-9.]+$/)
            if (numMatch && numMatch[0].indexOf(".") !== -1) return
            if (!numMatch) token = "0."
        } else if (token === "%" || token === "!" || token === ")") {
            if (ops.indexOf(last) !== -1 || last === "(" || last === ".") return
        }

        hasError = false
        lastOp = "append"
        expr += token
        buttonFlash(token === "0." ? "." : token)
        scheduleEval(false)
    }

    function backspace() {
        hasError = false
        buttonFlash("⌫")
        if (expr.length > 0) {
            lastOp = "backspace"
            expr = expr.slice(0, -1)
            scheduleEval(false)
        }
    }

    function clear() {
        lastOp = "clear"
        buttonFlash("C")
        expr = ""
        preview = ""
        hasError = false
        _commitPending = false
        debounce.stop()
        abortQalc(false)
    }

    function commit() {
        buttonFlash("=")
        const trimmed = expr.trim()
        if (!trimmed || /[+−\-×÷^.(]$/.test(trimmed)) return
        scheduleEval(true)
    }

    function toggleAngle() {
        degMode = !degMode
        if (expr.trim()) scheduleEval(false)
    }

    function useHistoryItem(val) {
        hasError = false
        lastOp = "replace"
        expr = val
        scheduleEval(false)
    }

    function setHistoryLimit(val) {
        const clamped = Math.max(1, Math.min(100, Math.round(val)))
        if (root.historyLimit === clamped) return
        root.historyLimit = clamped
        configFile.setText(JSON.stringify({ historyLimit: clamped }))
        if (root.history.length > clamped) {
            root.history = root.history.slice(0, clamped)
            historyFile.setText(JSON.stringify(root.history))
        }
    }

    function removeHistoryItem(index) {
        if (index < 0 || index >= history.length) return
        const next = history.slice()
        next.splice(index, 1)
        history = next
        historyFile.setText(JSON.stringify(root.history))
    }

    function clearHistory() {
        history = []
        historyFile.setText("[]")
    }

    function copyResult() {
        const target = preview && !hasError ? preview : expr
        if (target) Quickshell.execDetached(["wl-copy", "--", target])
    }

    function abortQalc(restartAfter) {
        _evalGen++
        evalTimeout.stop()
        if (qalcProc.running) {
            _aborting = true
            _restartAfterAbort = restartAfter
            qalcProc.signal(9)
            qalcProc.running = false
        } else {
            _aborting = false
            _restartAfterAbort = false
        }
    }

    function scheduleEval(commitMode) {
        const trimmed = expr.trim()
        if (!trimmed || /[+−\-×÷^.(]$/.test(trimmed)) {
            _commitPending = false
            preview = ""
            hasError = false
            debounce.stop()
            abortQalc(false)
            return
        }
        _commitPending = _commitPending || commitMode
        if (commitMode) {
            debounce.stop()
            if (qalcProc.running) {
                if (_pendingExpr !== expr) {
                    abortQalc(true)
                }
                return
            }
            runQalc()
        } else {
            debounce.restart()
        }
    }

    function runQalc() {
        if (!expr.trim()) return
        if (qalcProc.running) {
            if (_pendingExpr !== expr) {
                abortQalc(true)
            }
            return
        }
        _aborting = false
        _restartAfterAbort = false
        _pendingExpr = expr
        _activeGen = ++_evalGen
        const angleOpt = degMode ? "angle deg" : "angle rad"
        qalcProc.command = ["qalc", "-t", "-s", angleOpt, "--", _pendingExpr]
        qalcProc.running = true
        evalTimeout.restart()
    }

    Timer {
        id: debounce
        interval: 55
        onTriggered: root.runQalc()
    }

    Timer {
        id: evalTimeout
        interval: 1500
        onTriggered: {
            if (!qalcProc.running) return
            const wasCommit = root._commitPending
            root._commitPending = false
            root.abortQalc(false)
            if (wasCommit) {
                root.hasError = true
                root.preview = I18n.t("error")
            } else {
                root.preview = ""
            }
        }
    }

    Process {
        id: qalcProc
        stdinEnabled: false
        environment: ({ LC_ALL: "C" })
        stdout: StdioCollector { id: outCol }
        stderr: StdioCollector { id: errCol }
        onExited: (code) => {
            evalTimeout.stop()
            if (root._aborting) {
                root._aborting = false
                const wantRestart = root._restartAfterAbort
                root._restartAfterAbort = false
                if (wantRestart && root.expr.trim() !== "") {
                    root.runQalc()
                }
                return
            }
            if (root._activeGen !== root._evalGen) return

            const rawOut = outCol.text.trim()
            const rawErr = errCol.text.trim()
            const failed = code !== 0 || rawOut === "" || rawOut.startsWith("error") || rawErr.startsWith("error")
            const exprMatches = (root.expr === root._pendingExpr)
            const wasCommit = root._commitPending && exprMatches
            if (wasCommit) {
                root._commitPending = false
            }

            if (failed) {
                if (wasCommit) {
                    root.hasError = true
                    root.preview = I18n.t("error")
                } else if (exprMatches) {
                    root.preview = ""
                }
            } else {
                const lines = rawOut.split("\n")
                const clean = lines[lines.length - 1].trim()
                if (exprMatches) root.hasError = false
                if (wasCommit) {
                    if (clean !== root._pendingExpr) {
                        const entry = { expr: root._pendingExpr, result: clean }
                        root.history = [entry].concat(root.history).slice(0, root.historyLimit)
                        historyFile.setText(JSON.stringify(root.history))
                    }
                    root.lastOp = "commit"
                    root.expr = clean
                    root.preview = ""
                } else if (exprMatches) {
                    root.preview = (clean !== root._pendingExpr) ? clean : ""
                }
            }

            if (root.expr !== root._pendingExpr && root.expr.trim() !== "") {
                if (root._commitPending) {
                    root.runQalc()
                } else {
                    debounce.restart()
                }
            }
        }
    }

    FileView {
        id: historyFile
        path: Theme.stateDir + "/calc-history.json"
        onLoaded: {
            try {
                const parsed = JSON.parse(text())
                if (Array.isArray(parsed)) {
                    root.history = root._configLoaded ? parsed.slice(0, root.historyLimit) : parsed
                }
            } catch (e) {}
        }
    }

    FileView {
        id: configFile
        path: Theme.stateDir + "/calc-config.json"
        onLoaded: {
            root._configLoaded = true
            try {
                const parsed = JSON.parse(text())
                if (parsed && typeof parsed.historyLimit === "number") {
                    root.historyLimit = Math.max(1, Math.min(100, Math.round(parsed.historyLimit)))
                }
            } catch (e) {}
            if (root.history.length > root.historyLimit) {
                root.history = root.history.slice(0, root.historyLimit)
            }
        }
        onLoadFailed: {
            root._configLoaded = true
            if (root.history.length > root.historyLimit) {
                root.history = root.history.slice(0, root.historyLimit)
            }
        }
    }
}
