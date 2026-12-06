// title: Medusas en aguas profundas
// Medusas luminosas laten en la oscuridad: cada contracción de la campana las
// impulsa hacia arriba mientras sus tentáculos ondulan y la nieve marina cae.

vec3 scene(vec2 p, float t, vec2 cell){
  vec3 col = mix(vec3(.01, .02, .06), vec3(.04, .16, .28), pow(p.y, 1.6));
  // faint light filtering down and slow currents
  float a = (p.x - .1)/(1.5 - p.y);
  col += vec3(.1, .25, .35) * smoothstep(.55, .85, noise(vec2(a*7., t*.05))) * p.y * .35;
  col += vec3(.03, .07, .1) * (fbm(vec2(p.x*1.5 + t*.01, p.y*2. - t*.008)) - .4);

  // marine snow drifting down, one bead per flake
  float snow = step(.993, hash12(vec2(cell.x, floor(cell.y + t*1.2))));
  col += vec3(.35, .45, .5) * snow * (.4 + .6*hash12(cell + 2.));

  for (int i = 0; i < 7; i++){
    float fi = float(i);
    float z = .45 + .55*hash11(fi*3.1 + .2);                    // nearness
    float h = hash11(fi*7.3 + 1.);
    float sp = .010 + .010*z;
    float x = (h - .5)*uAspect*.85 + .05*sin(t*.06 + fi*2.);
    float y = mod(hash11(fi*5.7)*1.7 + t*sp, 1.7) - .35;
    float beat = t*1.2*(.8 + .4*h) + fi*2.;
    float pulse = sin(beat);
    float s = .055 + .055*z;
    vec2 q = (p - vec2(x, y)) / s;
    q = rot(.15*sin(t*.2 + fi)) * q;
    vec3 tint = mix(vec3(1., .45, .85), vec3(.45, .85, 1.), hash11(fi*9.1));
    float fade = .45 + .55*z;

    // bell: upper half of an ellipse that squeezes and relaxes
    vec2 b = q / vec2(1. + .12*pulse, .78 - .12*pulse);
    float bl = length(b);
    float bell = smoothstep(1., .85, bl) * smoothstep(-.35, -.05, q.y);
    float rim = smoothstep(.65, .95, bl) * bell;
    float glow = bell*.35 + rim*.6 + exp(-length(q)*1.3)*.15;

    // tentacles and frilly oral arms
    float ty = -q.y;
    if (ty > 0. && ty < 5.){
      float wave = .18*sin(ty*2. - t*2. + fi) * (ty/5.);
      float u = (q.x + wave)*2.6;
      float strand = smoothstep(.22, 0., abs(fract(u) - .5)) * step(abs(q.x + wave), .95);
      glow += strand * (1. - ty/5.) * .45;
      float arm = smoothstep(.35, 0., abs(q.x + .25*sin(ty*1.6 - t*1.3 + fi))) * exp(-ty*.6);
      glow += arm * .5;
    }
    col += tint * glow * fade;
  }
  col += sparkle(cell, t, .01, 1.5) * vec3(.5, .8, 1.) * .4;
  return col;
}
