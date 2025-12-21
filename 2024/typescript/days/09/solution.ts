export function part1(input: string): number {
    let blocks = []
    blocks = input.trim().split('').map((num, i) => {
        return i % 2 === 0 ?
            Array().fill(i / 2, parseInt(num)) :
            Array().fill('.', parseInt(num))
    })
    console.log(blocks)
    return 1
}

export function part2(input: string): number {
    return 2
}
