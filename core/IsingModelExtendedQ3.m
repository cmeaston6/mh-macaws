%Question 3 , adapted from Q2 MH 1D Ising Model Simulation

%Parameters
temperatures=0.5:0.25:5;
samples=1000000;
latticePoints=50;
burnin=100000;
a = 1.5;

meanMagnetisation=zeros(1,length(temperatures));

for i=1:length(temperatures)
    temperature=temperatures(i);

    %generate sample configs with parameters 
    sampleConfigs=mh1DIsingnewE(temperature,samples,latticePoints,burnin,a);
    
    %calculate magnetisation for each configuration. 
    magnetisation=mean(sampleConfigs,2);
    
    %calculate mean absolute magnetisation
    meanMagnetisation(i) = mean(abs(magnetisation));
end

%Calculates energy using constant a to account for interactions between all pairs of spins  

function E = energy(spins,a)
N = length(spins);
E = 0;
for i = 1:N-1
    for j = i+1:N
        E = E + (spins(i)*spins(j))/(abs(i-j)).^a;
    end
end
E = -E;
end


%Metropolis-Hastings MCMC for a 1D Ising model
function sampleConfigs = mh1DIsingnewE(temperature, samples, latticePoints, burnin, a)


beta=1/temperature;


sampleConfigs = zeros(samples, latticePoints);

%generate a random starting spin configuration
A = [-1 1];
spins = zeros(1,latticePoints);
for i = 1:latticePoints
    spins(i) = randsample(A,1);
end

for i = 1:samples + burnin
    %flip one index to create a proposal new spin.
    flipIndex = randi(latticePoints);
    proposedSpins = spins;
    proposedSpins(flipIndex) = proposedSpins(flipIndex)*-1;

    %calculate the difference in energy
    energyChange = energy(proposedSpins,a) - energy(spins,a);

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
