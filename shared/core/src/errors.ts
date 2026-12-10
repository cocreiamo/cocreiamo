/** A failure that names the file and, where there is one, the field: the only way a loader fails. */
export class FileError extends Error {
    readonly file: string;
    readonly field: string;

    constructor(file: string, field: string, message: string) {
        super(`${file}${field === "" ? "" : `: ${field}`}: ${message}`);
        this.name = "FileError";
        this.file = file;
        this.field = field;
    }
}
