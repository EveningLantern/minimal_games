import wave, struct, math, os

os.makedirs('assets/sounds', exist_ok=True)

def gen(name, freq, dur, vol, rise=False, fall=False):
  with wave.open('assets/sounds/' + name, 'w') as f:
    f.setnchannels(1)
    f.setsampwidth(2)
    f.setframerate(44100)
    samples = int(44100 * dur)
    for i in range(samples):
      f_val = freq
      if rise: f_val += 500 * (i / samples)
      if fall: f_val -= max(0, freq - 50) * (i / samples)
      
      # Envelope to avoid click
      env = 1.0
      if i < 200: env = i / 200
      elif i > samples - 200: env = (samples - i) / 200
      
      v = int(vol * env * 32767 * math.sin(2 * math.pi * f_val * i / 44100))
      f.writeframes(struct.pack('<h', v))

gen('paddle_hit.wav', 120, 0.1, 0.4)
gen('brick_break.wav', 500, 0.05, 0.3)
gen('wall_bounce.wav', 800, 0.05, 0.2)
gen('powerup_catch.wav', 400, 0.25, 0.3, rise=True)
gen('life_lost.wav', 250, 0.4, 0.4, fall=True)
gen('level_clear.wav', 600, 0.3, 0.3, rise=True)
