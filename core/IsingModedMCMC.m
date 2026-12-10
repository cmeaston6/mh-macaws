clear;
clc;

%parameters for mh1DIsing
%large range of values for temperature.
temperatures=0.5:0.25:5;
samples=1000000;
latticePoints=50;
burnin=100000;
J=1;

meanMagnetisation=zeros(1,length(temperatures));
figs = gobjects(1,length(temperatures));

for i=1:length(temperatures)
    temperature=temperatures(i);

    %generate sample configs with parameters 
    sampleConfigs=mh1DIsing(temperature,samples,latticePoints,burnin,J);
    
    %calculate magnetisation for each configuration. 
    magnetisation=mean(sampleConfigs,2);
    
    %calculate mean absolute magnetisation
    meanMagnetisation(i) = mean(abs(magnetisation));

    %plot histogram for magnetisation
    figs(i) = figure;
    histogram(magnetisation,-1-1/latticePoints:2/latticePoints:1+1/latticePoints,'Normalization','probability');
    xlim([-1-1/latticePoints 1+1/latticePoints]);
    xlabel('Magnetisation');
    ylabel('Probablity');
    title(['Magnetis. at T=',num2str(temperature)]);
end

%plot mean absolute magnetisation against temperature
fig = figure;
plot(temperatures,meanMagnetisation,'o-', 'LineWidth',2);
xlabel('Temperature');
ylabel('Mean absolute magnetisation');
title('Mean absolute magnetisation against temperature');
xlim([0 max(temperatures)]);
ylim([0 1]);
grid on;

% Bring in the core functions folder
dir = fileparts(mfilename('fullpath'));
cd(dir); cd('..');
addpath('./core')

figure_exporter('q2_meanMagnetisation',fig,1.5,0.65);

figset = [figs(1), figs(7), figs(19)];
new_fig = figure;
t = tiledlayout(new_fig, 1, 3);

for i = 1:3
    ax = findobj(figset(i), 'Type', 'axes');
    axCopy = copyobj(ax, t);
    axCopy.Layout.Tile = i;
end

figure_exporter('q2_Ts',new_fig,3.5,1)


%calculates the energy of a spin given J.
function hamiltonian = energy(spins, J)
    n = length(spins);
    hamiltonian = 0;
    for i = 1:n-1
        hamiltonian = hamiltonian + spins(i)*spins(i+1);
    end
    hamiltonian = -J*hamiltonian;
end

%Metropolis-Hastings MCMC for a 1D Ising model, by default (and for the
%purposes of our question, J=1)
function sampleConfigs = mh1DIsing(temperature, samples, latticePoints, burnin, J)

    %determine beta
    beta=1/temperature;
    
    %initiate sample configurations matrix 
    sampleConfigs = zeros(samples, latticePoints);
    
    %generate a random starting spin configuration
    spins = zeros(1,latticePoints);
    for i = 1:latticePoints
        spins(i) = 2 * randi([0,1]) - 1;
    end
    
    for i = 1:samples + burnin
        %flip one index to create a proposal new spin.
        flipIndex = randi(latticePoints);
        proposedSpins = spins;
        proposedSpins(flipIndex) = proposedSpins(flipIndex)*-1;
    
        %calculate the difference in energy
        energyChange = energy(proposedSpins, J) - energy(spins, J);
    
        %since in our proposal distribution g(x_{t+1}|x_{t}) = g(x_{t}|x_{t+1})
        %our acceptance probability is just min(1, f(x_{t+1})/f(x_{t})
        acceptenceProb = min(1, exp(-beta*energyChange));
    
        %accept proposal with probability acceptenceProb
        if rand < acceptenceProb
            spins = proposedSpins;
        end
    
        %add spins to our samples
        if i > burnin
            sampleConfigs(i-burnin,:) = spins;
        end
    end

end