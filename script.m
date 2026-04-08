m      = 1000;         % Mass of car (kg)
mu     = 0.8;          % Efficiency
R      = 0.30578;      % Radius of wheel (m)
C_d    = 0.30;         % Drag coefficient 
A_f    = 2.2;          % Frontal area of the vehicle (m^2)
fr     = 0.0328;       % Rolling resistance coefficient
rho    = 1.2256;       % Density of air (kg/m^3)
g      = 9.8;          % gravitatonal acceleration (m/s^2)

d_safe = 25;           %safe distance for ACC
d_buffer = 5;          %Buffer distance
Vref   = 10;           %refernce speed of ego car for CC in M/s

FilterWindowLen = 5;
FilterSTD = 3;

Bus;
