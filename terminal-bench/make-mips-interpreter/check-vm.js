const assert = require("node:assert/strict");
const {MIPSVM, loadElf} = require("./submission/vm");
const vm = new MIPSVM();
for (let x = 0; x < 65536; x++) {
  const imm = x < 32768 ? x : x - 65536;
  assert.equal(vm.signExtend16(x), imm);
  for (const base of [0, 1, 0x7fffffff, 0x80000000, 0xffffffff]) {
    vm.registers[1] = base;
    vm.addiu(2, 1, x);
    assert.equal(vm.registers[2], (base + imm) >>> 0);
    vm.pc = (base + 4) >>> 0;
    vm.beq(1, 1, vm.signExtend16(x));
    assert.equal(vm.pc, (base + 4 + 4 * imm) >>> 0);
  }
}
const elf = Buffer.alloc(92);
elf.writeUInt32BE(0x7f454c46);
elf[4] = 1;
elf[5] = 1;
elf.writeUInt16LE(8, 18);
elf.writeUInt32LE(0x1000, 24);
elf.writeUInt32LE(52, 28);
elf.writeUInt16LE(32, 42);
elf.writeUInt16LE(1, 44);
elf.writeUInt32LE(1, 52);
elf.writeUInt32LE(84, 56);
elf.writeUInt32LE(0x1000, 60);
elf.writeUInt32LE(8, 68);
elf.writeUInt32LE(12, 72);
elf.writeUInt32LE(0x24020007, 84); // addiu $v0, $zero, 7
elf.writeUInt32LE(0x03e00008, 88); // jr $ra
const {entry, memory} = loadElf(elf);
assert.equal(entry, 0x1000);
assert.equal(memory[entry], 0x24020007);
vm.memory = memory;
assert.equal(vm.runProgram(entry), 7);
console.log("Passed all 65,536 immediates, five boundary registers per instruction, and a two-instruction ELF.");
