function energy(spins)

end

function sampleConfigs = mh1DIsing(temperature, samples, latticePoints, burnin)
%determine beta
boltzmannConstant = 1.380649e-23;
beta = 1/(temperature*boltzmannConstant);

%initiate sample configurations matrix & burnin check
sampleConfigs = zeros(samples-burnin, latticePoints);
burninCheck = 0;

%generate a random starting spin configuration
A = [-1 1];
spins = zeros(1,latticePoints);
for i = 1:latticePoints
    spins(i) = randsample(A,1);
end

for i = 1:samples
    %flip one index to create a proposal new spin.
    flipIndex = randi(latticePoints);
    proposedSpins = spins;
    proposedSpins(flipIndex) = proposedSpins(flipIndex)*-1;

    %calculate the difference in energy
    energyChange = energy(proposedSpins) - energy(spins);

    %since in our proposal distribution g(x_{t+1}|x_{t}) = g(x_{t}|x_{t+1})
    %our acceptance probability is just min(1, f(x_{t+1})/f(x_{t})
    acceptenceProb = min(1, exp(-beta*energyChange));

    %accept proposal with probability acceptenceProb
    if rand < acceptenceProb
        spins = proposedSpins;
    end

    %add spins to our samples
    if i > burnin
        sampleConfigs(i,:) = spins;
    end
    burninCheck = burninCheck + 1;
end
end

%main thing needed to do is to create the energy function.
%also need to run tests to check that the burnin is working correctly, but
%can't do this until energy function is sorted.