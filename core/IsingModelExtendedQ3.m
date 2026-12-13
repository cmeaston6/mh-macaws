%Question 3 , adapted from Q2 MH 1D Ising Model Simulation

%Parameters
temperatures=0.5:0.25:5;
samples=400000;
burnin=10000;
data = [];
dataA = [];
MatrixAN = [25 1.5;
    50 1.5;
    50 2;
    50 3];

% Bring in the core functions folder
dir = fileparts(mfilename('fullpath'));
cd(dir); cd('..');
addpath('./core')

rng(1);

for k=1:4
    latticePoints = MatrixAN(k,1);
    a = MatrixAN(k,2);

meanMagnetisation=zeros(1,length(temperatures));

for i=1:length(temperatures)
    temperature=temperatures(i);

    %generate sample configs with parameters 
    magnetisation=mh1DIsingnewE(temperature,samples,latticePoints,burnin,a);
    
    %calculate mean magnetisation for each configuration. 
    meanMagnetisation(i) = mean(abs(magnetisation));
    
    if a == 1.5
        data(end+1,:) = [latticePoints, temperature, meanMagnetisation(i)];
    end

    if latticePoints == 50
        dataA(end+1,:) = [a, temperature, meanMagnetisation(i)];
    end
end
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

function diff = calculateEnergyChange(spins, k, distanceMatrix)
    % The energy difference is 0 when spins(i) and spins(j) aren't flipped
    N = length(spins);
    nonZeroIndexes = [1:k-1, k+1:N]; % Prevent division by 0
    diffVector = 2*spins(k) * (spins(nonZeroIndexes)./distanceMatrix(k,nonZeroIndexes));
    diff = sum(diffVector);
end


%Metropolis-Hastings MCMC for a 1D Ising model
function magnetisation = mh1DIsingnewE(temperature, samples, latticePoints, burnin, a)

beta=1/temperature;

% Likely a faster way to do this, but this is still an improvement
distanceMatrix = zeros(latticePoints);
for i = 1:latticePoints
    for j = 1:latticePoints
        if i ~= j
            distanceMatrix(i,j) = abs(i-j)^a;
        end
    end
end


magnetisation = zeros(samples, 1);

%generate a random starting spin configuration
spins = zeros(1,latticePoints);
for i = 1:latticePoints
    spins(i) = 2 * randi([0,1]) - 1;
end

for i = 1:samples + burnin
    %flip one index to create a proposed new spin.
    flipIndex = randi(latticePoints);

    %calculate the difference in energy
    %energyChange = energy(proposedSpins,a) - energy(spins,a);
    energyChange = calculateEnergyChange(spins, flipIndex, distanceMatrix);

    %since in our proposal distribution g(x_{t+1}|x_{t}) = g(x_{t}|x_{t+1})
    %our acceptance probability is just min(1, f(x_{t+1})/f(x_{t})
    acceptenceProb = min(1, exp(-beta*energyChange));

    %accept proposal with probability acceptenceProb
    if rand < acceptenceProb
        spins(flipIndex) = -spins(flipIndex);
    end

    %add spins to our samples
    if i > burnin
        magnetisation(i-burnin) = mean(spins);
    end
end

end
%plotting for different N
systemSizes = unique(data(:, 1));
fig = figure('Color', 'w');
hold on;
for k = 1:length(systemSizes)
    N = systemSizes(k);
    rowsAtN = data(data(:, 1) == N, :);

    temperatures = unique(rowsAtN(:, 2));
    meanAbsMu = zeros(size(temperatures));

    for j = 1:length(temperatures)
        T = temperatures(j);
        runMeans = rowsAtN(rowsAtN(:, 2) == T, 3);
        meanAbsMu(j) = mean(runMeans);
    end

    plot(temperatures, meanAbsMu, 'o-', 'LineWidth', 2, 'MarkerSize', 3, 'DisplayName', sprintf('N = %d', N));
end
hold off;
xlabel('Temperature, T');
ylabel('Mean absolute magnetisation, $\langle|\mu|\rangle$', 'Interpreter', 'latex');
title('Long-range Ising model');
legend('Location', 'best');
ylim([0, 1]);
grid on;
set(gca, 'FontSize', 14);
xlim([0.5,5]);
ylim([0,1]);
figure_exporter("q3_magnetisation_a", fig, 1, 0.5)

%plotting for different a
aValues = unique(dataA(:, 1));
fig = figure('Color', 'w');
hold on;
for k = 1:length(aValues)
    currentA = aValues(k);
    rowsAtA = dataA(dataA(:, 1) == currentA, :);

    temperaturesForA = unique(rowsAtA(:, 2));
    meanAbsMu = zeros(size(temperaturesForA));

    for j = 1:length(temperaturesForA)
        currentT = temperaturesForA(j);
        runMeans = rowsAtA(rowsAtA(:, 2) == currentT, 3);
        meanAbsMu(j) = mean(runMeans);
    end
    plot(temperaturesForA, meanAbsMu, 'o-', 'LineWidth', 2, 'MarkerSize', 3, 'DisplayName', sprintf('a = %g', currentA));
end

hold off;
xlabel('Temperature, T');
ylabel('Mean absolute magnetisation, $\langle|\mu|\rangle$', 'Interpreter', 'latex');
title('Long-range Ising model');
legend('Location', 'best');
ylim([0, 1]);
grid on;
set(gca, 'FontSize', 14);
xlim([0.5,5]);
ylim([0,1]);
figure_exporter("q3_magnetisation_b", fig, 1, 0.5)