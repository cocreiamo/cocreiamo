// The similarity of two texts as the ratio of the longest matching blocks, 2 * matches / total length. It
// is the measure `no two requirements state the same` names (maxStatementSimilarityPercent), written
// out so that the threshold keeps the meaning it had when the check used Python's difflib.

interface Block {
    readonly a: number;
    readonly b: number;
    readonly size: number;
}

/** The index of each character of `b`, without the characters that make up more than 1% of a text of 200 characters or more (they match everything and say nothing). */
function indexOf(b: readonly string[]): Map<string, number[]> {
    const index = new Map<string, number[]>();
    b.forEach((character, at) => {
        const found = index.get(character);
        if (found === undefined) index.set(character, [at]);
        else found.push(at);
    });
    const total = b.length;
    if (total >= 200) {
        const popular = Math.floor(total / 100) + 1;
        for (const [character, found] of index)
            if (found.length > popular) index.delete(character);
    }
    return index;
}

function longestMatch(
    a: readonly string[],
    b: readonly string[],
    index: ReadonlyMap<string, number[]>,
    aLow: number,
    aHigh: number,
    bLow: number,
    bHigh: number,
): Block {
    let bestA = aLow;
    let bestB = bLow;
    let bestSize = 0;
    let lengths = new Map<number, number>();
    for (let i = aLow; i < aHigh; i += 1) {
        const next = new Map<number, number>();
        for (const j of index.get(a[i] ?? "") ?? []) {
            if (j < bLow) continue;
            if (j >= bHigh) break;
            const size = (lengths.get(j - 1) ?? 0) + 1;
            next.set(j, size);
            if (size > bestSize) {
                bestA = i - size + 1;
                bestB = j - size + 1;
                bestSize = size;
            }
        }
        lengths = next;
    }
    // Extend the match with the characters the index left out (the popular ones).
    while (bestA > aLow && bestB > bLow && a[bestA - 1] === b[bestB - 1]) {
        bestA -= 1;
        bestB -= 1;
        bestSize += 1;
    }
    while (
        bestA + bestSize < aHigh &&
        bestB + bestSize < bHigh &&
        a[bestA + bestSize] === b[bestB + bestSize]
    )
        bestSize += 1;
    return { a: bestA, b: bestB, size: bestSize };
}

/** 2 * M / T for the two texts: 1 for equal texts, 0 for texts that share nothing. */
export function ratio(first: string, second: string): number {
    const a = [...first];
    const b = [...second];
    if (a.length + b.length === 0) return 1;
    const index = indexOf(b);
    const queue: [number, number, number, number][] = [
        [0, a.length, 0, b.length],
    ];
    let matches = 0;
    for (let next = queue.pop(); next !== undefined; next = queue.pop()) {
        const [aLow, aHigh, bLow, bHigh] = next;
        const block = longestMatch(a, b, index, aLow, aHigh, bLow, bHigh);
        if (block.size === 0) continue;
        matches += block.size;
        if (aLow < block.a && bLow < block.b)
            queue.push([aLow, block.a, bLow, block.b]);
        if (block.a + block.size < aHigh && block.b + block.size < bHigh)
            queue.push([
                block.a + block.size,
                aHigh,
                block.b + block.size,
                bHigh,
            ]);
    }
    return (2 * matches) / (a.length + b.length);
}
