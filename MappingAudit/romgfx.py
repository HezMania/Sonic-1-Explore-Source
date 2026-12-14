"""Read Genesis graphics from an assembled ROM for audits and probes."""

def unpack_nem(rom,ptr):
    """Read Nemesis tile data, including inline escapes and optional XOR mode."""
    header = int.from_bytes(rom[ptr:ptr+2],"big")
    ptr += 2
    codes = {}
    nib = 0
    while rom[ptr] != 255:
        if rom[ptr] & 128:
            nib = rom[ptr] & 15
            ptr += 1
        info, code = rom[ptr:ptr+2]
        ptr += 2
        codes[info & 15,code] = (((info >> 4) & 7) + 1, nib)
    bit = (ptr+1)*8
    def read(n):
        nonlocal bit
        val = 0
        for _ in range(n):
            val = val*2 + (rom[bit//8] >> (7-bit%8) & 1)
            bit += 1
        return val
    out = bytearray()
    length = (header & 32767)*64
    while len(out) < length:
        code = 0
        for n in range(1,9):
            code = code*2+read(1)
            if n==6 and code==63:
                run,value = read(3)+1,read(4)
                break
            if (n,code) in codes:
                run,value = codes[n,code]
                break
        else:
            raise ValueError(('Invalid Nemesis packet at bit', bit))
        out.extend([value]*run)
    assert len(out)==length
    if header & 32768:
        for i in range(8,length):
            out[i] ^= out[i-8]
    return bytes(out)
