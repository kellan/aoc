import { runCli, sampleText } from "../util/cli";
import { lines } from "../util/lines";
import { sum, product } from "../util/sum";


export function part1(input: string) {
    const homework = lines(input).map(l => l.trim()).map(l => l.split(/\s+/))
    const answers = []
    for (let i = 0; i < homework[0]?.length; i++) {
        let c = homework.map(col => col[i])
        let [op, ...nums] = [...c].reverse()
        if (op === '+') {
            answers.push(sum(nums.map(Number)))
        } else {
            answers.push(product(nums.map(Number)))
        }
    }
    return sum(answers)
}

export function part2(input: string) {
}

if (import.meta.main && process.env.NODE_ENV !== "test") {

    runCli({
        dir: import.meta.dir,
        part1,
        part2
    });
}
