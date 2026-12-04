
using Arrow
using DataFrames
using Colors
using CairoMakie
using ProgressMeter
using Base.Threads
CairoMakie.activate!(px_per_unit = 1)
using ModernGL

fig= Figure(size = (1920 , 1080),antialiasing = true, 
    amsamples = 8,lowclip = :black,
    shading = NoShading , depth_shift = -1f-5 # Common values are 2, 4, 8, or 16
)
ax = Axis(fig[1, 1], 
    aspect = DataAspect(), xlabel = "x", ylabel = "y")
# ax = Axis3(fig[1, 1] ,viewmode = :free,azimuth =-0.3pi,aspect=:data,xgridcolor="red",ygridcolor="green",zgridcolor="blue",zspinecolor_1="blue",zspinecolor_2="blue" ,xspinecolor_1="red",xspinecolor_2="red" ,yspinecolor_1="green",yspinecolor_2="green" )
# autolimits!(ax)


# sl = Slider(fig[2, 1], range = -2pi:0.01:2pi, startvalue = -2pi)

slider_val = Observable(0.0)


res,dim1L,dim2L = open("result.txt", "r") do f
    line1 = readline(f)
    line2 = readline(f) # This reads the second line!
    line3 = readline(f)
    return (
        parse(Int, line1), 
        parse(Float32, line2), 
        parse(Float32, line3)
    )
end

X = LinRange(-dim1L,dim1L,res+1)
Y = LinRange(0.01,(2*dim2L)+0.01,res+1)
table = Arrow.Table("zEsN32_5000.arrow")
mat = table.P
T =reshape(mat,res+1,res+1)
Re = getproperty.(T, :re)
Im = getproperty.(T, :im)
G = Re .+ (Im .* im)
# print(G)
# print(angle(T1[5,6]))
T2 = G

# B = (rem2pi.(angle.(G) .+ ((2*pi)/3),RoundDown)) .*((360)/(2*pi))
B = angle.(G)
Bsh = lift(s -> B .+ s, slider_val)
BshAd = @lift((rem2pi.(($Bsh),RoundDown)) .* ((360)/(2*pi)))
T2 = (atan.(abs.(T2))) .* ((2*100)/pi)
# update_colors(v) = LCHab.(B, v, T2)
# Ms = lift(update_colors, sl.value)
# M = LCHab.(getindex.(Ms, 1), getindex.(Ms, 2), getindex.(Ms, 3))
Ms =@lift(LCHab.(T2, 80, ($BshAd)))
heatmap!(ax, X, Y,Ms,interpolate = true)
# wait(display(fig))
F = 200;
p = Progress(F; dt=0, desc="Rendering Animation: ", color=:cyan)

record(fig, "E32_5000.mp4", range(-2pi, 2pi, length=F); framerate = 30) do s
    slider_val[] = s 
    next!(p) # Update the observable, which triggers the 'lift'
end