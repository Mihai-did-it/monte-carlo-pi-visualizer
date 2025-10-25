#!/bin/bash


make clean && make monte_carlo # Rebuild the sincos executable .
(./monte_carlo -n 2500 ) > monte.dat # Place 2500  data points into a file .

awk '{print $3, $4, $5}' monte.dat > montereviewed.dat   #this command will split the output of monte carllo into just the last 3 columns which is the information we really need


awk 'NR>1' montereviewed.dat > montereviewed2.dat   #this command will use NR>1 to skip the first line and print the rest of montereviewed into a new .dat file




#below will be for second plot


./monte_carlo -n 16700 -r $RANDOM | tail -n +2 | awk '{ print NR, $2 - 3.141592653589793238462643383279502884197 }' > secondgraph_1.dat #these lines are responsible for finding the error my subtracting the estimated pi - real pi
./monte_carlo -n 16700 -r $RANDOM | tail -n +2 | awk '{ print NR, $2 - 3.141592653589793238462643383279502884197 }' > secondgraph_2.dat  # tail part of the code is skipping the header line
./monte_carlo -n 16700 -r $RANDOM | tail -n +2 | awk '{ print NR, $2 - 3.141592653589793238462643383279502884197 }'> secondgraph_3.dat  #next i use awk to extract and calculate the error
./monte_carlo -n 16700 -r $RANDOM | tail -n +2 | awk '{ print NR, $2 - 3.141592653589793238462643383279502884197 }' > secondgraph_4.dat #this gets sent to 4 seperate .dat files which are going to be used by GNU plot later in the script




#this section is for the second graph (error estimation)
gnuplot <<END  
set terminal pdf                                         #this is just setting the output to be in PDF format
set output "figure3.pdf"                                  # the output will be called figure 3
set title "Estimated error from Monte Carlo program"      # this is the title
set xlabel "# of iterations"                              # x axis name
set yrange [-1:1]                                         #the y axis of the graph will range from -1 to 1


set logscale x 2                                         # I had to use logscale in order to get the xaxis spread to match what was in the pdf. THis is scaling it to a power of 2
set xrange [1:24000]                                     # this is the x axis range

set xzeroaxis                                           # this makes a dotted line cross the x axis so that it is visible in the graph
set ylabel "my estimated pi - pi"                            # this is the y axis title

plot for [i=1:4] 'secondgraph_'.i.'.dat' using 1:2 with lines title ""   # this is a for loop which will go through the "second graph" .dat files i created earlier which held the error evaluations. I used lines for this one in order to match the pdf doc

END


# This section is for the first plot. (red and blue dots) .
gnuplot <<END
set terminal pdf                 #type of output
set output "monte.pdf"            #name of output
set title "monte first graph"       # this is the title
set xlabel "x"                     #axis name
set ylabel "y"                     #axis name
set xrange [0:1]                   #axis range
set yrange [0:1]                    # aszis range

set object 1 circle at 0,0 size 1 front fillstyle empty border lc rgb 'black'     #this is just making the circle that is surrounding the origin with a radius of 1

set zeroaxis   #this will draw a line showung the axis 

set size ratio 1   #this makes the graphs x and y axis the same size creating a square graph (in order to match the pdf)

set palette defined (0 "blue", 1 "red")     # i used the pallette function in order to assign 0 to blue and 1 to red in order to color the dots on the graph. I tried making a conditional but decided to take this approach isntead.
unset colorbox                               # when using the palette it makes this weird colorbox on the side of the graph; I used unset in order to get rid of that box and match the assignment pdf more accurately
plot 'montereviewed2.dat' using 1:2:3 with dots lc palette title ""     # this plots column 1,2 as the x and y coordinates. The third column is used to determine the color of that specific dot depending on 1 or 0



END
