# Syntax

### General Info

Put each instruction on a new line. Semicolons between instructions is optional.    

Labels are defined by any string that begins with a letter or underscore and is followed by any sequence of letters, numbers, underscores, or periods.
To define a label, append a colon to the end.

Example label definition: `label.example:`  
Example label use: `bnz label.example`  

Labels are local by default. To make labels global, use `.global`  

Example: `.global label.example`

Comments begin with a `#` and continue until the end of the line

Ex: `add r1 r2 r3 # this is a comment`

Valid registers: `r0` - `r31`  
`r0` is enforced by the hardware to be identically 0  
`sp` (stack pointer) is an alias for `r31`  
`bp` (base pointer)  is an alias for `r30`  
`ra` (return address) is an alias for `r29`

Valid control registers:

`cr0` - `cr9` and `cr12` (`cr10` and `cr11` are reserved and rejected)  
`psr` (processor status register) is an alias for `cr0`  
`pid` (process ID) is an alias for `cr1`  
`isr` (interrupt status register) is an alias for `cr2`  
`imr` (interrupt mask register) is an alias for `cr3`  
`epc` (exceptional PC) is an alias for `cr4`  
`flg` (flags) is an alias for `cr5`  
`efg` (exceptional flags) is an alias for `cr6`  
`tlba` (tlb fault address) is an alias for `cr7`
`ksp` (kernel stack pointer) is an alias for `cr8`  
`cid` (core ID) is an alias for `cr9`  
`tlbf` (TLB fault flags) is an alias for `cr12`  

You can pass any nonzero number of .s files into the assembler and it will produce a single `.hex` file.
Whenever the assembler is called, exactly one of the files passed in must contain a `_start` label.

### RRR Instructions

Instructions that take two register operands have have one register target  

Syntax is `op rA, rB, rC` where op is a valid RRR instruction or macro. `rA` will be the target, `rB` and `rC` are inputs. Commas between things are optional.

### RRI Instructions

Instructions that take a register and an immediate operand, and target a register.

Syntax is `op rA, rB, imm`, with `rA` the target and `rB` and `imm` the operands. `imm` can be in base 2 (prefix with 0b), 8 (prefix with 0o), 10, or 16 (prefix with 0x), and can be prefixed with a minus to indicate it should be negated. The case of the b, o, or x does not matter. Base 10 immediates cannot begin with a 0. `imm` could also be a label, assuming that the label is defined somewhere in the file. The label will be converted to a pc-relative offset and an error will be raised if this value does not fit in the instruction encoding.

A label (or `.define` name) may be followed by an offset: `label + imm` or `label - imm`, where `imm` is an integer literal on the same line. The offset is added to the label's address before any other conversion, so a pc-relative operand encodes `(label + imm) - (pc + 4)` and `.fill label + imm` stores the absolute address `label + imm`. Examples: `lw r1, [table + 8]`, `adpc r2, buf - 4`, `movi r3, data + 12`, `.fill table + 4`.

Examples:  `add r1, r0, 10`, `add r1, r0, 0xA`, and `add r1, r0, 0b1010` are all equivalent. Something like `add r1, r0, -1` is also allowed, and so is `sw r1, [r2, data_0]`

Note that the immediates that are possible to be encoded varies per instruction. The assembler will throw an error if you give an instruction an immediate it cannot encode. See the [ISA](https://github.com/b-Rocks2718/Dioptase/blob/main/docs/ISA.md) for info on what immediates are supported for each instruction. 

#### Memory Instructions

Memory instructions are special because they are RRI instructions that have the option to do a preincrement or postincrement. In addition, when a register is used as an address, it must be enclosed in square brackets. For `swa` and `lwa` (abosulte addressing), labels cannot be used as the immediate (use pc-relative addressing to access labels).  

Examples:  
`lwa r1, [r2]` no offset  
`lwa r1, [r2, imm]` signed offset  
`lwa r1, [r2, imm]!` preincrement  
`lwa r1, [r2], imm` postincrement  

The syntax for `swa` is analagous. 

`sw` and `lw` do pc-relative addressing.
For `sw` and `lw`, the only offset type allowed is signed immediate. The register address can be ommitted, and a different encoding will be used.

Example: `swr r1, [label]` and `swr r1, [r0, label]` are usually equivalent, but the former allows for `label` to be further away than the latter.  

### Multiply, Divide, and Bit Counts

`mul`, `mulh`, `mulhu`, `div`, `divu`, `mod`, and `modu` are RRR instructions: `mul r1, r2, r3`.
`mul` is the only one with an RRI form, taking a signed 12 bit immediate: `mul r1, r2, 10`.

`clz`, `ctz`, and `popc` take one source register, like `not`: `clz r1, r2`.

### Conditional Move and Set

`cmov<cc> rA, rB` copies `rB` into `rA` when condition `cc` holds, and `set<cc> rA` writes 1 or 0 into `rA`.
`cc` is the suffix of the matching branch mnemonic (`bz` -> `cmovz` / `setz`, `bnps` -> `cmovnps` / `setnps`), so the conditions are
`z`, `nz`, `s`, `ns`, `c`, `nc`, `o`, `no`, `ps`, `nps`, `g`, `ge`, `l`, `le`, `a`, `ae`, `b`, and `be`.
There is no unconditional form; use `mov`. Neither instruction accepts an immediate.

Example:

```
cmp   r1, r2
cmovl r1, r2    # r1 = max(r1, r2), signed
setb  r3        # r3 = (r1 < r2) unsigned, from the same flags
```

### RI Instructions

Just lui for now

`lui rA imm`

### I Instructions

PC-relative branches, such as `bnz loop` where `loop` is a label defined somewhere.

### RR Instructions

Branch and link, such as `bl r1, r2`
The first operand, which specifies where the pc will be stored, can be optionally omitted. If it is, `r0` will be used.  

### Trap

`trap`

The instruction takes no operands. Software chooses the trap operation by
loading:

- `r1` with a trap code
- `r2-r8` trap-specific arguments

Currently, trap code `0` is `exit`, and `r2` carries the 32-bit exit status
value

## Macros

`nop` - Alias for `and r0, r0, r0` (which is the same as `.fill 0`). Has no effect when executed.  

`push rA` - Alias for `swa rA [sp, -4]!` (decrement sp, then store)

`pop rA` - Alias for `lwa rA, [sp], 4` (load, then increment sp)

`pshw rA` - Alias for `swa rA [sp, -4]!` 

`popw rA` - Alias for `lwa rA, [sp], 4` 

`pshd rA` - Alias for `sda rA [sp, -4]!` 

`popd rA` - Alias for `lda rA, [sp], 4` 

`pshb rA` - Alias for `sba rA [sp, -4]!` 

`popb rA` - Alias for `lba rA, [sp], 4`  

`mov rA, rB` - Alias for `add rA, rB, r0` when`rA` and `rB` are not control registers. If at least one is a control register, then this is an alias for a `crmv` instruction.  

`movi rA, imm` - Alias for
```
lui rA, (imm & 0xFFFFFC00)
addi rA, rA, (imm & 0x3FF)
```

Can put any 32 bit value in a register

`call target` - Alias for
```
movu r29, target
movl r29, target
br   r29, r29
```
`target` may be an integer literal or a label. For labels, `movu`/`movl` use
the assembler's PC-relative label encoding, so the following `br` reaches the
label and stores the return address in `r29`.

`ret` - Alias for  `jmp r29`

`jmp rA` - Alias for  `bra rA`

`jmp imm` - Alias for  `br imm`

`cmp rA, rB` - Alias for `sub r0, rA, rB`

`cmp rA, i` - Alias for `sub r0, rA, i`

Note the operand order: immediate `sub` computes `i - rB` (ISA.md), so
`cmp rA, i` sets flags for `i - rA`, the reverse of `cmp rA, rB` (which sets
flags for `rA - rB`). Ordered branches after `cmp rA, i` compare `i` against
`rA`: `cmp r1, 4` followed by `bbe` branches when `4 <= r1`, not when
`r1 <= 4`. `bz`/`bnz` are unaffected.

## Directives

`.global label` - makes label global

`.origin a` - places the code following the directive at address `a` (integer literal or `.define`/`-D` constant). Will error if you give it a value less than the current pc (can use it to forward, not backward). Only available in kernel mode.

`.text`, `.data`, `.rodata`, and `.bss` create sections starting at the next available address.

For **user** programs, sections are laid out using the ELF layout rules described above.

For **kernel** programs, these sections are supported as well:
- Any content before the first explicit section directive goes into an *implicit* section.
- The implicit section is placed first in the output image.
- Each section is padded up to a multiple of 512 bytes, then the sections are concatenated.
- The assembler uses a fixed order after the implicit section: `.text`, `.rodata`, `.data`, `.bss`.
- A final **end section** is emitted after `.bss` and contains a single word `0xAAAAAAAA`; its address can be used to compute the padded `.bss` size.
- `.origin` is only allowed in kernel mode and only before selecting an explicit section.
- In kernel mode, `.bss` does **not** emit bytes; it only advances the section size.
- Kernel section load bases can be specified with `.text_load addr`, `.rodata_load addr`, `.data_load addr`, and `.bss_load addr`.
  These set the **runtime** addresses used for labels and pc-relative immediates but do **not** change the file layout.
  They must appear before any content in the corresponding section. `.bss_load` also sets the runtime address of the end section
  to `BSS_LOAD + padded_bss_size`. If omitted, runtime bases default to the concatenated file offsets.

`.fill imm` - sign extends `imm` to 32 bits, then places the value in the binary at the location of the `.fill`; `imm` may be an integer literal, a label (absolute address), or a `.define`/`-D` constant

`.fild imm` - fill 16 bit immediate

`.filb imm` - fill 8 bit immediate

`.fill`, `.fild`, and `.filb` emit bytes in little-endian order within the output word stream 

.align n - align the current location to the next multiple of `n` bytes (power of 2), emitting zero bytes as padding; in `.bss` this only increases the size without emitting data

`.space n` - expands to `.filb 0`, repeated `n` times; `n` may be an integer literal or a `.define`/`-D` constant (labels are not allowed). In `.bss` it only increases the size without emitting data.

`.define NAME n` - macro for defining constants
