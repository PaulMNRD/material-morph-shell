pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// User configuration: ~/.config/material-morph-shell/config.json, deep-merged
// over the defaults declared in schema/config.schema.json and validated key by
// key. A bad key falls back to its default with one warning; a file that is
// not valid JSON keeps the last good settings. Saving the file reloads it.
Singleton {
    id: root

    readonly property string configDir: (Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config") + "/material-morph-shell"
    // Built-in themes and schemas sit next to the shell directory, both in a
    // checkout and in the installed package (see docs/decisions.md).
    readonly property string dataDir: Quickshell.shellDir + "/.."
    readonly property string path: configDir + "/config.json"

    readonly property var schema: root.parseSchema(schemaFile.text())
    readonly property var defaults: root.defaultOf(schema)

    // The merged configuration. Read sections through the aliases below.
    property var values: defaults

    readonly property string theme: values.theme
    readonly property var island: values.island
    readonly property var font: values.font
    readonly property var animations: values.animations
    readonly property var modules: values.modules

    function parseSchema(text: string): var {
        try {
            return JSON.parse(text);
        } catch (e) {
            console.error(`[config] cannot read ${schemaFile.path}: ${e.message}`);
            return {};
        }
    }

    function apply(text: string): void {
        let user;
        try {
            user = JSON.parse(text);
        } catch (e) {
            console.warn(`[config] ${root.path} is not valid JSON (${e.message}); keeping the previous settings`);
            return;
        }
        const report = (key, message) => console.warn(`[config] ${key || "(root)"}: ${message}`);
        const merged = root.check(user, root.schema, "", report);
        root.values = merged === undefined ? root.defaults : merged;
        console.info(`[config] loaded ${root.path}`);
    }

    function clone(value: var): var {
        return value === undefined ? undefined : JSON.parse(JSON.stringify(value));
    }

    function defaultOf(s: var): var {
        if (s.default !== undefined)
            return root.clone(s.default);
        if (s.properties) {
            const out = {};
            for (const key in s.properties) {
                const d = root.defaultOf(s.properties[key]);
                if (d !== undefined)
                    out[key] = d;
            }
            return out;
        }
        return undefined;
    }

    function typeOk(value: var, type: string): bool {
        switch (type) {
        case "object":
            return value !== null && typeof value === "object" && !Array.isArray(value);
        case "array":
            return Array.isArray(value);
        case "integer":
            return Number.isInteger(value);
        case "number":
            return typeof value === "number" && isFinite(value);
        case "string":
            return typeof value === "string";
        case "boolean":
            return typeof value === "boolean";
        }
        return true;
    }

    // Returns the validated value (objects: merged with defaults), or
    // undefined when invalid. Problems go to `report` when one is given.
    // Supports the schema keywords listed in config.schema.json's description.
    function check(value: var, s: var, key: string, report: var): var {
        const fail = message => {
            if (report)
                report(key, `${message}; using the default (${JSON.stringify(root.defaultOf(s))})`);
            return undefined;
        };

        if (s.oneOf) {
            for (const alternative of s.oneOf) {
                const result = root.check(value, alternative, key, null);
                if (result !== undefined)
                    return result;
            }
            return fail(`${JSON.stringify(value)} is not allowed`);
        }
        if (s.type && !root.typeOk(value, s.type))
            return fail(`expected ${s.type}, got ${JSON.stringify(value)}`);
        if (s.enum && !s.enum.includes(value))
            return fail(`must be one of ${s.enum.map(e => JSON.stringify(e)).join(", ")}`);
        if (typeof value === "number") {
            if (s.minimum !== undefined && value < s.minimum)
                return fail(`must be at least ${s.minimum}`);
            if (s.exclusiveMinimum !== undefined && value <= s.exclusiveMinimum)
                return fail(`must be greater than ${s.exclusiveMinimum}`);
            if (s.maximum !== undefined && value > s.maximum)
                return fail(`must be at most ${s.maximum}`);
        }
        if (typeof value === "string" && s.minLength !== undefined && value.length < s.minLength)
            return fail("must not be empty");
        if (Array.isArray(value) && s.items) {
            for (let i = 0; i < value.length; i++) {
                if (root.check(value[i], s.items, key, null) === undefined)
                    return fail(`item ${i} (${JSON.stringify(value[i])}) is not allowed`);
            }
            return value.slice();
        }
        if (s.properties && root.typeOk(value, "object")) {
            const out = {};
            for (const k in value) {
                if (!(k in s.properties) && report)
                    report(key ? `${key}.${k}` : k, "unknown key, ignored");
            }
            for (const k in s.properties) {
                if (k === "$schema")
                    continue;
                const sub = s.properties[k];
                const result = value[k] === undefined ? undefined : root.check(value[k], sub, key ? `${key}.${k}` : k, report);
                const merged = result === undefined ? root.defaultOf(sub) : result;
                if (merged !== undefined)
                    out[k] = merged;
            }
            return out;
        }
        return value;
    }

    FileView {
        id: schemaFile

        path: root.dataDir + "/schema/config.schema.json"
        blockLoading: true
    }

    FileView {
        id: configFile

        path: root.path
        watchChanges: true
        printErrors: false

        onFileChanged: reload()
        onLoaded: root.apply(text())
        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound) {
                console.info(`[config] no config at ${root.path}; using the defaults. Copy examples/config.json there to customise.`);
            } else {
                console.warn(`[config] cannot read ${root.path} (${FileViewError.toString(error)}); using the defaults`);
            }
            root.values = root.defaults;
        }
    }
}
