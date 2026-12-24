import numpy as np, matplotlib.pyplot as plt
from scipy.signal import upfirdn
from pathlib import Path
P=Path('figures'); P.mkdir(exist_ok=True)
plt.rcParams.update({'font.family':'DejaVu Sans','font.size':9,'axes.titlesize':10,'axes.labelsize':9,'figure.dpi':170})
rng=np.random.default_rng(42)
def rrc(beta=.35, span=4, sps=8):
 t=np.arange(-span*sps/2,span*sps/2+1)/sps; h=np.zeros_like(t,dtype=float)
 for i,x in enumerate(t):
  if abs(x)<1e-12: h[i]=1+beta*(4/np.pi-1)
  elif beta and abs(abs(x)-1/(4*beta))<1e-10: h[i]=beta/np.sqrt(2)*((1+2/np.pi)*np.sin(np.pi/(4*beta))+(1-2/np.pi)*np.cos(np.pi/(4*beta)))
  else: h[i]=(np.sin(np.pi*x*(1-beta))+4*beta*x*np.cos(np.pi*x*(1+beta)))/(np.pi*x*(1-(4*beta*x)**2))
 return h/np.sqrt(np.sum(h*h))
h=rrc(); sps=8
for name,M,kind in [('QPSK',4,'psk'),('8-PSK',8,'psk'),('64-QAM',64,'qam')]:
 n=1024; d=rng.integers(M,size=n)
 if kind=='psk': sy=np.exp(1j*(2*np.pi*d/M+(np.pi/4 if M==4 else 0)))
 else:
  m=int(np.sqrt(M)); I=2*(d%m)-(m-1); Q=2*(d//m)-(m-1); sy=(I+1j*Q)/np.sqrt(42)
 tx=upfirdn(h,sy,up=sps); tx=tx[:n*sps]
 fig,ax=plt.subplots(2,1,figsize=(6.3,3.5),constrained_layout=True)
 t=np.arange(min(len(tx),360))/sps
 ax[0].plot(t,tx.real[:len(t)],color='#222222',lw=.8,label='In-phase I');ax[0].plot(t,tx.imag[:len(t)],color='#777777',lw=.8,ls='--',label='Quadrature Q')
 ax[0].set(xlabel='Time (symbol periods)',ylabel='Amplitude',title=f'{name}: complex baseband waveform (first 45 symbols)');ax[0].grid(True,alpha=.3);ax[0].legend(ncol=2,frameon=False,loc='upper right')
 N=2**15; X=np.fft.fftshift(np.fft.fft(tx*np.hanning(len(tx)),N)); f=np.fft.fftshift(np.fft.fftfreq(N,1))
 ax[1].plot(f,20*np.log10(np.abs(X)/np.max(np.abs(X))+1e-9),color='#222222',lw=.8);ax[1].set(xlim=(-.5,.5),ylim=(-80,3),xlabel='Normalized frequency (cycles/sample)',ylabel='Magnitude (dB)',title='FFT magnitude spectrum');ax[1].grid(True,alpha=.3)
 fig.savefig(P/f'{name}_wave_spectrum.png',bbox_inches='tight');plt.close(fig)

def flow(fname,title,boxes):
 fig,ax=plt.subplots(figsize=(6.1,4.7)); ax.set_xlim(0,10); ax.set_ylim(0,len(boxes)*1.05+1.1); ax.axis('off')
 ax.text(5,len(boxes)*1.05+.75,title,ha='center',va='center',fontsize=10,fontweight='bold')
 ys=list(reversed([.65+i*1.05 for i in range(len(boxes))]))
 for i,((head,sub),y) in enumerate(zip(boxes,ys)):
  ax.text(5,y,head+'\n'+sub,ha='center',va='center',fontsize=8.3,bbox=dict(boxstyle='round,pad=.42',fc='white',ec='#444444',lw=.9),linespacing=1.2)
  if i<len(ys)-1: ax.annotate('',(5,ys[i+1]+.34),(5,y-.34),arrowprops=dict(arrowstyle='->',lw=1,color='#444'))
 fig.savefig(P/f'{fname}.png',bbox_inches='tight');plt.close(fig)
flow('cnn_flow','CNN modulation recognition', [('I/Q signal','complex baseband samples'),('Frame slicing','1024 samples per frame'),('I/Q tensor','two input channels'),('CNN feature extraction','convolution + ReLU + pooling'),('Softmax','class scores'),('Decision','predicted modulation class')])
flow('frame_flow','helperModClassFrameGenerator(x, windowLength, stepSize, offset, sps)', [('Inputs','x and frame parameters'),('Frame count','floor formula from signal length'),('Start offset','offset + random integer in [0,sps]'),('Window extraction','take windowLength samples'),('Normalization','divide by square root of mean power'),('Advance','start index += stepSize'),('Output','normalized frame matrix y')])
flow('classify_flow','classify(trainedNet, unknownFrames)', [('Input','network and formatted I/Q frames'),('Forward pass','CNN layer-by-layer calculation'),('Logits','un-normalized class evidence'),('Softmax','scores for each modulation'),('Decision','choose maximum score'),('Outputs','predicted labels and scores')])
