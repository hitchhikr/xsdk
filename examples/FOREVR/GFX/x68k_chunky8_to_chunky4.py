# Convert 8 bit chunky files into 4 bit chunky bit files.
# By Franck "hitchhikr" Charlet.

from pathlib import Path
import sys
import os

def convert_chunky(chunky8_name, chunky4_name, size, width):
    if(int(size) & 1):
        print("Invalid file size.")
        return
    with open(chunky8_name, "rb") as f:
        chunky_8_buffer = bytearray()
        print("Reading chunky 8 file...")
        chunky_8_buffer = f.read(int(size))
    global raw_samples
    global scale
    chunky_4_buffer = bytearray(int(size))
    print("Converting file...")
    with open(chunky4_name, "wb") as f:
        print("Writing chunky 4 data...")
        dest = 0
        # all sprites
        for o in range(int(width / 16)):
            # complete sprite
            for n in range(2):
                l = 0
                # 16 lines
                for j in range(16):
                    k = 0
                    # 8 pixels at a time
                    for i in range(4):
                        datum_1 = int(chunky_8_buffer[(k * 2) + l + (n * 8) + (o * 16)])
                        datum_2 = int(chunky_8_buffer[(k * 2) + 1 + l + (n * 8) + (o * 16)])
                        chunky_4_buffer[dest] = (datum_1 << 4) | datum_2
                        f.write(chunky_4_buffer[dest].to_bytes(1, "little"))
                        k += 1
                        dest += 1
                    # next line in source
                    l += width
    print("Done.")
    return

def main():
    print('x68k_chunk8_to_chunky4 by Franck "hitchhikr" Charlet.')
    if len(sys.argv) < 4:
        print("Usage: x68k_chunk8_to_chunky4 <chunky8 file> <chunky4 file> <width>")
        return
    size_chunky8 = os.path.getsize(sys.argv[1])
    convert_chunky(sys.argv[1], sys.argv[2], size_chunky8, int(sys.argv[3]))

if __name__ == "__main__":
    main()
