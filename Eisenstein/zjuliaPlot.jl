
using Arrow
using DataFrames
using Colors
using GLMakie
using ModernGL
GLMakie.activate!()
fig= Figure(size = (1500, 1500),antialiasing = true, 
    amsamples = 8,lowclip = :black,
    shading = NoShading , depth_shift = -1f-5 # Common values are 2, 4, 8, or 16
)
ax = Axis(fig[1, 1], 
    aspect = DataAspect(), xlabel = "x", ylabel = "y")
# ax = Axis3(fig[1, 1] ,viewmode = :free,azimuth =-0.3pi,aspect= (1, 1, 1),xgridcolor="red",ygridcolor="green",zgridcolor="blue",zspinecolor_1="blue",zspinecolor_2="blue" ,xspinecolor_1="red",xspinecolor_2="red" ,yspinecolor_1="green",yspinecolor_2="green" )
# autolimits!(ax)


sl = Slider(fig[2, 1], range = 0:0.01:1, startvalue = 0)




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

X = LinRange(-dim1L,dim1L,res+1)
Y = LinRange(0.01,(2*dim2L)+0.01,res+1)
# Y= LinRange(-dim2L,dim2L,res+1)
# Z = X' .+ Y .* im
table = Arrow.Table("zEsN24_5000.arrow")
mat = table.P
T =reshape(mat,res+1,res+1)
Re = getproperty.(T, :re)
Im = getproperty.(T, :im)
G = Re .+ (Im .* im)
# print(G)
# print(angle(T1[5,6]))
T2 = G

Bo = (rem2pi.(angle.(G) ,RoundDown)) .*((360)/(2*pi))
# .*((360)/
# Bo = (rem2pi.(angle.(G) ,RoundDown)) .* ((360)/(2*pi))


# Bo = rem2pi.(angle.(G),RoundDown)
B = replace(Bo, NaN => 0.0)

# T4o = abs.(G)
# T4 = replace(T4o, NaN => 0.0)
# Bsh = lift(s -> B .+ s, sl.value)
# BshAd = @lift((rem2pi.(($Bsh),RoundDown)) .* ((360)/(2*pi)))
# T2 = (atan.(abs.(T2))) .* ((2*100)/pi)
# min_val, max_val = extrema(T2)
# M_inverted =  T2 .* 0.4
T3 = (atan.(abs.(T2))) ./ pi
# .* (2/pi)



# print(maximum(T3))
# Bsh = lift(s -> T2 .* s, sl.value)

#  update_colors(v) = LCHab.(B, v, T2)
#  Ms = lift(update_colors, sl.value)
#  M = LCHab.(getindex.(Ms, 1), getindex.(Ms, 2), getindex.(Ms, 3))
# Ms =@lift(RGB.(LCHab.(M_inverted, 100, ($BshAd))))
# Ms =@lift(RGB.(LCHab.($Bsh, 100, B)))
# Ms =LCHab.(T2.* 0.4,T2 .* 1.1, B)
# Ms =HSL.(LCHab.(M_inverted, 100,B ))
 
# Bc = round.(B ./ 30) .* 30
Ms =HSL.(B,T3 .+ 0.5,  T3  )
# print(B)

# using Statistics
# avg_diff = diff(B, dims=1)
# print(avg_diff)

function get_slope(Z)
    # 1. Calculate change in X and Y directions
    # diff(Z, dims=2) compares columns (horizontal slope)
    # diff(Z, dims=1) compares rows (vertical slope)
    dz_dx = diff(Z, dims=2)
    dz_dy = diff(Z, dims=1)

    # 2. To keep the matrix the same size as the original, 
    # we pad the edges with zeros (or repeat the last value)
    dz_dx = hcat(dz_dx, zeros(size(Z, 1)))
    dz_dy = vcat(dz_dy, zeros(1, size(Z, 2)))

    # 3. Magnitude of the slope (Hypotenuse of the gradients)
    slope = .√(dz_dx.^2 .+ dz_dy.^2)
    return slope
end


F = get_slope(T3)
# Fc = round.(F ./ 30) .* 30
# heatmap!(ax, X, Y,F,interpolate = true)

 contour!(ax,X,Y,F, levels = -1:0.0001:1)
# wait(display(fig))

# surface!(ax, X, Y,B, color=T4 ,
               
#     colormap = :gist_rainbow
# )
wait(display(fig))
