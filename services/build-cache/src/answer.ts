/** A JSON answer that no cache between the job and the Worker keeps. */
export function answer(status: number, body: object, headers?: Record<string, string>): Response {
    return Response.json(body, { status, headers: { "Cache-Control": "no-store", ...headers } });
}
