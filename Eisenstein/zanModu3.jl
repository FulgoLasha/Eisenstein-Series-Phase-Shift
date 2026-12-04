
using Arrow
using DataFrames
using Colors
# using CairoMakie
using ProgressMeter
using Base.Threads
# CairoMakie.activate!(px_per_unit = 1)
using ModernGL
using GLMakie
GLMakie.activate!()
fig= Figure(size = (1920 , 1080),antialiasing = true, 
    amsamples = 8,lowclip = :black,
    shading = NoShading , depth_shift = -1f-5 # Common values are 2, 4, 8, or 16
)
ax = Axis(fig[1, 1], 
    aspect = DataAspect(), xlabel = "x", ylabel = "y")
# ax = Axis3(fig[1, 1] ,viewmode = :free,azimuth =-0.3pi,aspect= (1, 1, 1),xgridcolor="red",ygridcolor="green",zgridcolor="blue",zspinecolor_1="blue",zspinecolor_2="blue" ,xspinecolor_1="red",xspinecolor_2="red" ,yspinecolor_1="green",yspinecolor_2="green" )
# autolimits!(ax)


slider_val = Observable(0.0)




res,dim1L,dim2L = open("result.txt", "r") do f
    line1 = readline(f)
    line2 = readline(f) # This reads the second line!
    line3 = readline(f)
    return (
        parse(Int, line1), 
        parse(Float64, line2), 
        parse(Float64, line3)
    )
end

# res,dim1L,dim2L =10,10,10;
function cayley(w)

    return(im*((1+w)/(1-w)))
end
X = LinRange(-dim1L,dim1L,res+1)
# Y = LinRange(0.01,(2*dim2L)+0.01,res+1)
Y= LinRange(-dim2L,dim2L,res+1)
wX = LinRange(-dim1L,dim1L,res+1)
# Y = LinRange(0.01,(2*dim2L)+0.01,res+1)
wY= LinRange(-dim2L,dim2L,res+1) .* im

M = [wx+wy for wy in wY for wx in wX ]

# Mvec = vec(M)
#  display(Mvec)

# display(cayley.(Mvec))
# CMvec = cayley.(M)

# p = sortperm(CMvec, by = x -> (imag(x), real(x)))
# display(CMvec[p])

function nearestCay(w)
    global M
    cayw = cayley(w) 
    return argmin((abs.(M .- cayw)))
end

permDes = nearestCay.(M)

# # Z = X' .+ Y .* im
table = Arrow.Table("zEsN52_5000.arrow")
matOld = table.P

mat = matOld[permDes]
# function OneToOne(arg,C){
    
#     return C[arg]
# }



T =reshape(mat,res+1,res+1)
# function Nearest(w){
    
#     wx= real(w)
#     wy= imag(w)
#     argX = argmin(abs.(global X .- wx))
#     argY = argmin(abs.(global Y .- wy))
#     return global Q[argX,argY]
# }
# T = Nearest.(M)
# # T = 

Re = getproperty.(T, :re)
Im = getproperty.(T, :im)
G = Re .+ (Im .* im)



# # print(G)
# # print(angle(T1[5,6]))
T2 = G

B = (rem2pi.(angle.(G) .+ ((2*pi)/3),RoundDown)) .*((360)/(2*pi))
# # # B = (rem2pi.(angle.(G) ,RoundDown)) .*((360)/(2*pi))
# # Bs = angle.(G)
# # B = replace(Bs, NaN => 0.0)
# # Bsh = lift(s -> B .+ s, slider_val)
# # BshAd = @lift((rem2pi.(($Bsh),RoundDown)) .* ((360)/(2*pi)))
T2 = (atan.(abs.(T2))) .* ((2*100)/pi)
# # # min_val, max_val = extrema(T2)
# # M_inverted =  T2 .* 0.4
# # M_inverteds = replace(M_inverted, NaN => 0.0)
# # BshAds = @lift(replace($BshAd, NaN => 0.0))
# # Ms =@lift(LCHab.(M_inverteds  , 100, ($BshAds)))
Ms =LCHab.(M_inverted, 100,B )
heatmap!(ax, X, Y,Ms)
wait(display(fig))
# # F = 200;
# p = Progress(F; dt=0, desc="Rendering Animation: ", color=:cyan)

# record(fig, "E52Cayley.mp4", range(-2pi, 2pi, length=F); framerate = 30) do s
#     slider_val[] = s 
#     next!(p) # Update the observable, which triggers the 'lift'
# end