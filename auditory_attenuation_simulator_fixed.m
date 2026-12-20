function auditory_attenuation_simulator
% Frequency-Selective Auditory Attenuation Simulator
% Save this file as auditory_attenuation_simulator.m and run it.
% A built-in demo signal is loaded automatically, so the plots are not blank.
% Load your own WAV file using the Load WAV button.

audioIn = [];
audioOut = [];
fs = 44100;
audioPlayer = [];
currentFile = 'Built-in demonstration signal';

audiogramFreq = [250 500 1000 2000 4000 8000];
profiles = {
    'Normal hearing',         [0  0  0  0  0  0]
    'High-frequency loss',    [5 10 15 30 50 60]
    'Low-frequency loss',     [45 35 20 10  5  5]
    'Flat moderate loss',     [35 35 40 40 35 40]
    'Sloping mild-to-severe', [10 15 25 40 55 70]
};

fig = uifigure('Name','Frequency-Selective Auditory Attenuation Simulator', ...
    'Position',[60 50 1250 780]);
main = uigridlayout(fig,[5 4]);
main.RowHeight = {55,65,'1x','1x',38};
main.ColumnWidth = {190,190,'1x','1x'};
main.Padding = [12 10 12 10];
main.RowSpacing = 8;
main.ColumnSpacing = 10;

heading = uilabel(main,'Text','Frequency-Selective Auditory Attenuation Simulator', ...
    'FontSize',19,'FontWeight','bold');
heading.Layout.Row = 1;
heading.Layout.Column = [1 4];

controls = uipanel(main,'Title','Simulation controls');
controls.Layout.Row = 2;
controls.Layout.Column = [1 4];
cg = uigridlayout(controls,[1 7]);
cg.ColumnWidth = {105,190,95,'1x',110,110,90};
cg.Padding = [8 5 8 5];

b = uibutton(cg,'push','Text','Load WAV','ButtonPushedFcn',@loadAudio);
b.Layout.Column = 1;
profileDrop = uidropdown(cg,'Items',profiles(:,1),'Value','High-frequency loss', ...
    'ValueChangedFcn',@updateProcessing);
profileDrop.Layout.Column = 2;
strengthLabel = uilabel(cg,'Text','Effect: 100%');
strengthLabel.Layout.Column = 3;
strengthSlider = uislider(cg,'Limits',[0 1.5],'Value',1, ...
    'MajorTicks',[0 0.5 1 1.5],'ValueChangedFcn',@strengthChanged);
strengthSlider.Layout.Column = 4;
b = uibutton(cg,'push','Text','Play original','ButtonPushedFcn',@playOriginal);
b.Layout.Column = 5;
b = uibutton(cg,'push','Text','Play processed','ButtonPushedFcn',@playProcessed);
b.Layout.Column = 6;
b = uibutton(cg,'push','Text','Stop','ButtonPushedFcn',@stopAudio);
b.Layout.Column = 7;

axOriginal = uiaxes(main);
axOriginal.Layout.Row = 3; axOriginal.Layout.Column = [1 2];
title(axOriginal,'Original audio spectrogram');
axProcessed = uiaxes(main);
axProcessed.Layout.Row = 3; axProcessed.Layout.Column = [3 4];
title(axProcessed,'Attenuated audio spectrogram');
axResponse = uiaxes(main);
axResponse.Layout.Row = 4; axResponse.Layout.Column = [1 2];
title(axResponse,'Frequency-dependent attenuation');
xlabel(axResponse,'Frequency (Hz)');
ylabel(axResponse,'Gain (dB)');
grid(axResponse,'on');

infoPanel = uipanel(main,'Title','Audio and simulation information');
infoPanel.Layout.Row = 4; infoPanel.Layout.Column = [3 4];
infoText = uitextarea(infoPanel,'Editable','off', ...
    'Position',[10 10 540 245], ...
    'Value',{'Preparing demonstration signal...'});
status = uilabel(main,'Text','Loading built-in demonstration signal...', ...
    'FontColor',[0.1 0.3 0.1]);
status.Layout.Row = 5; status.Layout.Column = [1 4];

% Create a four-second multi-frequency demonstration signal.
% It is synthetic and is not a recording of a human voice.
t = (0:1/fs:4-1/fs)';
env = 0.55 + 0.45*sin(2*pi*2*t).^2;
audioIn = env .* (0.28*sin(2*pi*180*t) + ...
                  0.23*sin(2*pi*420*t) + ...
                  0.18*sin(2*pi*900*t) + ...
                  0.13*sin(2*pi*1800*t) + ...
                  0.09*sin(2*pi*3200*t));
audioIn = audioIn / max(abs(audioIn));
updateProcessing();
status.Text = 'Demo signal ready. Load a WAV file or change the profile.';

    function loadAudio(~,~)
        [file,path] = uigetfile({'*.wav','WAV audio (*.wav)'}, ...
            'Select speech or ambient WAV audio');
        if isequal(file,0), return; end
        try
            [x,newFs] = audioread(fullfile(path,file));
            if isempty(x), error('The selected audio file is empty.'); end
            if size(x,1) < 32, error('The audio file is too short to analyze.'); end
            audioIn = x;
            fs = newFs;
            currentFile = file;
            stopAudio();
            updateProcessing();
            status.Text = ['Loaded: ' file];
        catch ME
            uialert(fig,ME.message,'Could not load audio');
        end
    end

    function strengthChanged(~,~)
        strengthLabel.Text = sprintf('Effect: %.0f%%',100*strengthSlider.Value);
        updateProcessing();
    end

    function updateProcessing(~,~)
        if isempty(audioIn), return; end

        idx = find(strcmp(profileDrop.Value,profiles(:,1)),1);
        hearingLoss = profiles{idx,2};

        % Illustrative mapping from audiogram thresholds to attenuation.
        % This is not a clinical hearing-aid prescription or fitting rule.
        attenuationAtPoints = min(0.65*hearingLoss,45)*strengthSlider.Value;

        n = size(audioIn,1);
        f = (0:floor(n/2))'*fs/n;
        fClamped = max(min(f,8000),250);
        attenuationDb = interp1(audiogramFreq,attenuationAtPoints, ...
            fClamped,'linear');
        attenuationDb(f<250) = attenuationAtPoints(1);
        attenuationDb(f>8000) = attenuationAtPoints(end);
        attenuationDb = max(0,min(55,attenuationDb));

        gainPositive = 10.^(-attenuationDb/20);
        if mod(n,2)==0
            gainFull = [gainPositive; flipud(gainPositive(2:end-1))];
        else
            gainFull = [gainPositive; flipud(gainPositive(2:end))];
        end

        X = fft(audioIn,[],1);
        audioOut = real(ifft(X.*gainFull,[],1));

        drawSpectrogram(axOriginal,audioIn,fs,'Original audio spectrogram');
        drawSpectrogram(axProcessed,audioOut,fs,'Attenuated audio spectrogram');

        cla(axResponse);
        semilogx(axResponse,max(f,1),-attenuationDb,'LineWidth',1.8);
        xlim(axResponse,[max(100,fs/n) min(12000,fs/2)]);
        ylim(axResponse,[-60 2]);
        title(axResponse,'Frequency-dependent attenuation');
        xlabel(axResponse,'Frequency (Hz)');
        ylabel(axResponse,'Gain (dB)');
        grid(axResponse,'on');

        duration = size(audioIn,1)/fs;
        peakIn = max(abs(audioIn(:)));
        peakOut = max(abs(audioOut(:)));
        rmsIn = sqrt(mean(audioIn(:).^2));
        rmsOut = sqrt(mean(audioOut(:).^2));

        infoText.Value = {
            ['File: ' currentFile]
            sprintf('Sampling rate: %.0f Hz',fs)
            sprintf('Duration: %.2f seconds',duration)
            ['Selected profile: ' profileDrop.Value]
            sprintf('Effect strength: %.0f%%',100*strengthSlider.Value)
            sprintf('Original peak amplitude: %.4f',peakIn)
            sprintf('Processed peak amplitude: %.4f',peakOut)
            sprintf('Original RMS: %.4f',rmsIn)
            sprintf('Processed RMS: %.4f',rmsOut)
            'Demo signal is synthetic, not recorded speech.'
            'Audiogram mapping is illustrative, not clinical.'
        };
        drawnow;
    end

    function playOriginal(~,~)
        if isempty(audioIn)
            uialert(fig,'Load a WAV file first.','No audio'); return;
        end
        stopAudio();
        audioPlayer = audioplayer(audioIn,fs);
        play(audioPlayer);
    end

    function playProcessed(~,~)
        if isempty(audioOut)
            uialert(fig,'No processed audio is available.','No audio'); return;
        end
        stopAudio();
        audioPlayer = audioplayer(audioOut,fs);
        play(audioPlayer);
    end

    function stopAudio(~,~)
        if ~isempty(audioPlayer)
            try
                stop(audioPlayer);
            catch
            end
        end
    end
end

function drawSpectrogram(ax,x,fs,plotTitle)
% Short-time Fourier transform spectrogram using basic MATLAB operations.
if size(x,2)>1
    x = mean(x,2); % Mono signal for visualization only.
end
x = x(:);
L = min(1024,length(x));
if L < 32
    cla(ax);
    title(ax,'Audio too short for spectrogram');
    return;
end

hop = max(1,floor(L/4));
nfft = max(1024,2^nextpow2(L));
% Hann window constructed directly to avoid a window-toolbox dependency.
if L == 1
    win = 1;
else
    win = 0.5 - 0.5*cos(2*pi*(0:L-1)'/(L-1));
end

starts = 1:hop:(length(x)-L+1);
S = zeros(floor(nfft/2)+1,length(starts));
for k = 1:length(starts)
    frame = x(starts(k):starts(k)+L-1).*win;
    spectrum = fft(frame,nfft);
    S(:,k) = abs(spectrum(1:floor(nfft/2)+1));
end

Sdb = 20*log10(S+1e-10);
maxDb = max(Sdb(:));
if ~isfinite(maxDb)
    maxDb = 0;
end
Sdb = max(Sdb,maxDb-80);

time = (starts-1)/fs;
freq = (0:floor(nfft/2))*fs/nfft;
cla(ax);
imagesc(ax,time,freq,Sdb);
axis(ax,'xy');
ylim(ax,[0 min(10000,fs/2)]);
xlabel(ax,'Time (s)');
ylabel(ax,'Frequency (Hz)');
title(ax,plotTitle);
colormap(ax,'turbo');
colorbar(ax);
end
