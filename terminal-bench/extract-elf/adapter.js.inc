'use strict';
const fs = require('node:fs');

const file = fs.readFileSync(process.argv[2]);
if (file.length < 16 || file.subarray(0, 4).toString('hex') !== '7f454c46') {
    throw new Error('Expected an ELF file');
}
const elfClass = file[4];
const encoding = file[5];
if (![1, 2].includes(elfClass) || ![1, 2].includes(encoding)) {
    throw new Error('Unsupported ELF class or encoding');
}
const wide = elfClass === 2;
const order = encoding === 1 ? 'LE' : 'BE';
const u16 = p => file['readUInt16' + order](p);
const u32 = p => file['readUInt32' + order](p);
const word = wide ? p => file['readBigUInt64' + order](p) : p => BigInt(u32(p));
function offset(n) {
    if (n > BigInt(file.length)) throw new Error('ELF offset exceeds file size');
    return Number(n);
}

const table = offset(word(wide ? 40 : 32));
const stride = u16(wide ? 58 : 46);
if (table === 0 || stride < (wide ? 64 : 40)) throw new Error('Missing section table');
function readSection(i) {
    const p = table + i * stride;
    return {
        name: u32(p),
        address: word(p + (wide ? 16 : 12)),
        start: word(p + (wide ? 24 : 16)),
        size: word(p + (wide ? 32 : 20)),
        link: u32(p + (wide ? 40 : 24)),
    };
}
const count = u16(wide ? 60 : 48) || offset(readSection(0).size);
const nameIndex = u16(wide ? 62 : 50);
const names = readSection(nameIndex === 0xffff ? readSection(0).link : nameIndex);
const namesEnd = offset(names.start + names.size);
const targetSections = new Set(SECTION_NAMES);
const memory = Object.create(null);
for (let n = 0; n < count; ++n) {
    const s = readSection(n);
    const nameStart = offset(names.start + BigInt(s.name));
    const nameEnd = file.indexOf(0, nameStart);
    if (nameEnd < nameStart || nameEnd >= namesEnd) throw new Error('Invalid section name');
    if (!targetSections.has(file.toString('ascii', nameStart, nameEnd))) continue;
    const payload = file.subarray(offset(s.start), offset(s.start + s.size));
    for (let i = 0; i + 4 <= payload.length; i += 4) {
        memory[String(s.address + BigInt(i))] =
            decodeWord(payload[i], payload[i+1], payload[i+2], payload[i+3]);
    }
}
console.log(JSON.stringify(memory));
