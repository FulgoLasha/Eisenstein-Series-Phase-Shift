
using GLMakie, Colors, Polylogarithms,Primes
using ProgressMeter
using Base.Threads
fig = Figure(size = (1000, 1000))
ax = Axis(fig[1, 1], xlabel = "x", ylabel = "y")

# Create a 10x10 matrix of random RGBA values
# rand() generates between 0 and 1
# Oklch_matrix = [LCHab(rand(0:0.1:100), rand(0:0.1:100), rand(0:0.1:360)) for i in 1:100, j in 1:100]
N = 10
res = 10
length = 5
buckets = [Vector{Vector{Float64}}() for _ in 1:nthreads()+2]
p = Progress(res; dt=0, desc="Computing... ")
dlist= divisors(N)
# H = [xs + ys*im for ys in LinRange(0.01,100,res), for xs in LinRange(-50,50,res)]
function q(t)
    return exp(2*pi*im*t)
end

function pEvenZeta(k)

    a = (-1)^((k/2)+1)
    
    num = ((2*pi)^k)*bernoulli(k)

    denom = 2*(factorial(k))
    return a*(num/denom)
end

function factorToSum(k)


    return (-1*((2*k)/(bernoulli(k))))
end

X = LinRange(-length,length,res)
Y = LinRange(0.01,2*length,res)
function Eisenstein6(k,N,dsors)
    local_data1 =Vector{Vector{Vector{Float64}}}(undef, res)
  @threads  for x in eachindex(X)
        tid = threadid()
        local_data2 =Vector{Vector{Float64}}(undef,res)
        for y in eachindex(Y)
        s=0
        t = X[x]+(Y[y]*im)
        for n in 1:N
          
            for d in eachindex(dsors)
               s += (n^(k-1))*((q(t))^(n*dsors[d])) 
            end
        end

        local_data2[y] = [((rem2pi( ((2*pi)/3)+ angle(+ (2*pEvenZeta(k))  *(1-(factorToSum(k)*s))  ),RoundDown)  )*((360)/(2*pi)))  ,  100  ,  (  ((2*100)/pi)*atan(abs(   (2*pEvenZeta(k))  *(1-(factorToSum(k)*s))  )  ))]
        end
   
        local_data1[x] = local_data2
    
    next!(p)
    end

    return local_data1
end

Ms = stack(Eisenstein6(6,N,dlist))'

# print(Ms)
M = LCHab.(getindex.(Ms, 1), getindex.(Ms, 2), getindex.(Ms, 3))

heatmap!(ax, collect(LinRange(-length,length,res)), collect(LinRange(0.01,2*length,res)), M)
wait(display(fig))
# # S =[[x,y] for x in 1:5,  y in 6:11 ]
# # J =[[x,y] for x in 1:5 for y in 6:11 ]
# # F=stack(S)
# # print(S[2][1])
