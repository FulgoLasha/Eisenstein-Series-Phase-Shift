using Mmap
using Arrow
using DataFrames
using Base.Threads

s = open("zsharedYeah.bin")
line = readline("result.txt")
res = parse(Int, line);
print(res)
A2 = mmap(s, Vector{ComplexF64}, (res+1)*(res+1))
# A2 = round.(A2,digits=4)
# A2 = reshape(A2, res+1,res+1)
# display(A2);
Arrow.write("zCmatrix.arrow", DataFrame(P=A2), compress=:lz4)


