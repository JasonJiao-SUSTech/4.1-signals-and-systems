  function y = FMmodulation(spf,fs)
  audioSrc = dsp.AudioFileReader('audio_mix_441.wav','SamplesPerFrame',spf,'PlayCount',inf);
  audioRC = dsp.SampleRateConverter('Bandwidth',30e3, 'InputSampleRate',audioSrc.SampleRate, 'OutputSampleRate',fs);
  [~,decimFactor] = getRateChangeFactors(audioRC);
  audioSrc.SamplesPerFrame = ceil(spf / fs * audioSrc.SampleRate / decimFactor) * decimFactor;
  x = audioRC(audioSrc());
  mod = comm.FMBroadcastModulator('AudioSampleRate', fs, 'SampleRate', fs);
  y = mod(x);
end
