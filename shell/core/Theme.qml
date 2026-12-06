pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Colour roles of the active theme. Components use these names only.
//
// `Config.theme` is a theme id or a path to a JSON file. An id is looked up in
// ~/.config/material-morph-shell/themes/<id>.json first, then in the built-in
// themes. Missing or invalid roles are filled from `material-default`, with a
// warning. Saving the theme file reloads it.
//
// Roles are exposed as `m3<role>`: QML reads `on<Upper>` names as signal
// handlers (see docs/decisions.md).
Singleton {
    id: root

    readonly property string fallbackId: "material-default"
    readonly property string userThemesDir: Config.configDir + "/themes"
    readonly property string builtinThemesDir: Config.dataDir + "/themes"

    readonly property var roles: {
        const props = root.parse(schemaFile.text(), schemaFile.path)?.properties?.colors?.properties;
        return props ? Object.keys(props) : [];
    }
    readonly property var fallback: root.parse(fallbackFile.text(), fallbackFile.path) ?? {
        colors: {}
    }

    // Candidate files for the configured theme, tried in order.
    readonly property var candidates: {
        const ref = Config.theme;
        if (ref.includes("/") || ref.endsWith(".json"))
            return [ref.startsWith("~/") ? Quickshell.env("HOME") + ref.slice(1) : ref];
        return [`${userThemesDir}/${ref}.json`, `${builtinThemesDir}/${ref}.json`];
    }
    property int candidateIndex: 0
    onCandidatesChanged: candidateIndex = 0

    // false until the configured theme (or the fallback) has been applied, so
    // the island never flashes the fallback colours at startup.
    property bool ready: false
    property string themeId: fallbackId
    property string name: fallback.name ?? ""
    property string variant: fallback.variant ?? "dark"
    property var colors: fallback.colors

    readonly property color m3primary: colors.primary
    readonly property color m3onPrimary: colors.onPrimary
    readonly property color m3primaryContainer: colors.primaryContainer
    readonly property color m3secondary: colors.secondary
    readonly property color m3tertiary: colors.tertiary
    readonly property color m3surface: colors.surface
    readonly property color m3surfaceContainerLow: colors.surfaceContainerLow
    readonly property color m3surfaceContainer: colors.surfaceContainer
    readonly property color m3surfaceContainerHigh: colors.surfaceContainerHigh
    readonly property color m3surfaceContainerHighest: colors.surfaceContainerHighest
    readonly property color m3outline: colors.outline
    readonly property color m3onSurface: colors.onSurface
    readonly property color m3onSurfaceVariant: colors.onSurfaceVariant
    readonly property color m3supportingText: colors.supportingText
    readonly property color m3workspaceOccupied: colors.workspaceOccupied
    readonly property color m3error: colors.error
    readonly property color m3onError: colors.onError
    readonly property color m3success: colors.success
    readonly property color m3brightness: colors.brightness

    function parse(text: string, path: string): var {
        try {
            return JSON.parse(text);
        } catch (e) {
            console.warn(`[theme] ${path} is not valid JSON (${e.message})`);
            return null;
        }
    }

    function apply(text: string, path: string): void {
        const theme = root.parse(text, path);
        if (!theme || typeof theme !== "object" || Array.isArray(theme)) {
            console.warn(`[theme] ${path} is not a theme; keeping ${root.themeId}`);
            return;
        }
        const given = theme.colors ?? {};
        const colors = {};
        const pattern = /^#([0-9a-fA-F]{6}|[0-9a-fA-F]{8})$/;
        const filled = [];
        for (const role of root.roles) {
            const value = given[role];
            if (typeof value === "string" && pattern.test(value)) {
                colors[role] = value;
            } else {
                if (value !== undefined)
                    console.warn(`[theme] ${path}: ${role} = ${JSON.stringify(value)} is not #RRGGBB or #AARRGGBB`);
                colors[role] = root.fallback.colors[role];
                filled.push(role);
            }
        }
        for (const role in given) {
            if (!root.roles.includes(role))
                console.warn(`[theme] ${path}: unknown colour role ${role}, ignored`);
        }
        if (filled.length > 0 && theme.id !== root.fallbackId)
            console.warn(`[theme] ${path}: ${filled.join(", ")} taken from ${root.fallbackId}`);

        root.themeId = theme.id ?? Config.theme;
        root.name = theme.name ?? root.themeId;
        root.variant = theme.variant ?? "dark";
        root.colors = colors;
        root.ready = true;
        console.info(`[theme] using ${root.themeId} (${path})`);
    }

    FileView {
        id: schemaFile

        path: Config.dataDir + "/schema/theme.schema.json"
        blockLoading: true
    }

    FileView {
        id: fallbackFile

        path: `${root.builtinThemesDir}/${root.fallbackId}.json`
        blockLoading: true
    }

    FileView {
        id: themeFile

        path: root.candidates[root.candidateIndex] ?? ""
        blockLoading: true
        watchChanges: true
        printErrors: false

        onFileChanged: reload()
        onLoaded: root.apply(text(), path)
        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound && root.candidateIndex + 1 < root.candidates.length) {
                // Switching path inside this handler drops the next read: defer it.
                Qt.callLater(() => root.candidateIndex++);
                return;
            }
            console.warn(`[theme] theme "${Config.theme}" not found (tried ${root.candidates.join(", ")}); using ${root.fallbackId}`);
            root.themeId = root.fallbackId;
            root.name = root.fallback.name ?? "";
            root.variant = root.fallback.variant ?? "dark";
            root.colors = root.fallback.colors;
            root.ready = true;
        }
    }
}
