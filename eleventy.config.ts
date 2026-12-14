import { createHash } from "node:crypto";
import { readFileSync } from "node:fs";

import { telemetryOn } from "./faro/flag.ts";

// What of Eleventy's configuration object this file uses.
interface EleventyConfig {
    addPassthroughCopy(path: string | Record<string, string>): void;
    addGlobalData(name: string, value: string | (() => unknown)): void;
    addDataExtension(
        extensions: string,
        options: { parser: (path: string) => Promise<unknown>; read: boolean },
    ): void;
}

export default function (eleventyConfig: EleventyConfig) {
    eleventyConfig.addPassthroughCopy("src/assets");
    eleventyConfig.addPassthroughCopy({ "src/favicon.ico": "favicon.ico" });
    eleventyConfig.addPassthroughCopy({
        "src/apple-touch-icon.png": "apple-touch-icon.png",
    });

    // The data of the site is typed too: a `.ts` file of _data is imported, and its default export is the data.
    eleventyConfig.addDataExtension("ts", {
        read: false,
        parser: async (path: string) =>
            ((await import(path)) as { default: unknown }).default,
    });

    eleventyConfig.addGlobalData("lang", "en");
    eleventyConfig.addGlobalData("telemetry", () => telemetryOn(process.env));

    eleventyConfig.addGlobalData("cssHash", () => {
        const css = readFileSync("./src/assets/css/site.css");
        return createHash("sha256").update(css).digest("hex").slice(0, 8);
    });

    return {
        dir: {
            input: "src",
            output: "_site",
            includes: "_includes",
            data: "_data",
        },
        markdownTemplateEngine: "njk",
        htmlTemplateEngine: "njk",
    };
}
