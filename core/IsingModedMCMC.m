%calculates the energy of a spin given J.
function hamiltonian = energy(spins, J)
    n = length(spins);
    hamiltonian = 0;
    for i = 1:n-1
        hamiltonian = hamiltonian + spins(i)*spins(i+1);
    end
    hamiltonian = -J*hamiltonian;
end

%Metropolis-Hastings MCMC for a 1D Ising model
function sampleConfigs = mh1DIsing(temperature, samples, latticePoints, burnin, J)

%determine beta
boltzmannConstant = 1.380649e-23;
beta = 1/(temperature*boltzmannConstant);

%initiate sample configurations matrix 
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

%i think by default J = 1 (so may be able to remove variable), but unsure
samples = mh1DIsing(50, 100, 10, 0, 1);
disp(samples)

%i'm not certain that we require beta for the task, would someone be able
%to look over this and check. 