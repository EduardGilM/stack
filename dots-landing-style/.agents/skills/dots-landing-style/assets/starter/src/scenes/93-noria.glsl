// title: Noria de feria
// Una noria iluminada gira despacio en la noche; sus luces recorren los radios
// cambiando de color y el agua del puerto la refleja temblando.

vec3 wheel(vec2 p, float t){
  vec2 c = vec2(.0, .56);
  float R = .3;
  vec2 q = p - c;
  float r = length(q);
  float ang = atan(q.y, q.x);
  float spin = t*.09;
  vec3 acc = vec3(0.);

  // legs of the support frame
  float legs = min(sdSeg(p, c, vec2(-.17, .2)), sdSeg(p, c, vec2(.17, .2))) - .005;
  acc += vec3(.20, .17, .25) * smoothstep(.004, -.004, legs);

  // rim and spokes
  float rim = abs(r - R) - .004;
  float a = ang - spin;
  float seg = TAU/16.;
  float sa = mod(a + seg*.5, seg) - seg*.5;
  float spoke = abs(sin(sa)*r) - .0025;
  spoke = max(spoke, r - R);
  float frame = min(rim, spoke);
  acc += vec3(.30, .26, .36) * smoothstep(.004, -.004, frame);

  // chasing bulbs along the rim and spokes, cycling through colours
  float idx = floor((a + PI)/(TAU/64.));
  float bulbA = (idx + .5)*(TAU/64.) - PI + spin;
  vec2 bp = c + R*vec2(cos(bulbA), sin(bulbA));
  float bd = length(p - bp);
  float phase = fract(idx/64.*3. - t*.35);
  vec3 hue = .55 + .45*cos(TAU*(phase + vec3(0., .33, .67)));
  acc += hue * (smoothstep(.009, .0, bd)*1.2 + exp(-bd*90.)*.5);
  // lights running along the spokes
  float along = fract(r*14. - t*.8);
  acc += hue * smoothstep(.006, 0., abs(sin(sa)*r)) * step(r, R) * smoothstep(.2, 0., abs(along - .5) - .3) * .5;

  // hanging gondolas, always upright
  for (int i = 0; i < 12; i++){
    float gi = float(i);
    float ga = gi*TAU/12. + spin;
    vec2 gp = c + R*vec2(cos(ga), sin(ga)) + vec2(0., -.03);
    float g = sdBox(p - gp, vec2(.018, .016)) - .005;
    vec3 gc = .55 + .45*cos(TAU*(gi/12. + vec3(0., .33, .67)));
    acc = mix(acc, gc*.75 + .1, smoothstep(.003, -.003, g));
    acc += vec3(1., .85, .6) * smoothstep(.01, 0., sdBox(p - gp - vec2(0., .003), vec2(.01, .005))) * .6;
  }
  // hub
  acc += vec3(1., .9, .7) * exp(-length(q)*60.);
  // warm glow around the whole wheel
  acc += vec3(.35, .15, .3) * exp(-abs(r - R)*14.) * .25;
  return acc;
}

vec3 scene(vec2 p, float t, vec2 cell){
  float hz = .2;
  vec3 col;
  // night sky warmed near the city
  col = mix(vec3(.18, .10, .22), vec3(.03, .03, .10), smoothstep(hz, .9, p.y));
  col += sparkle(cell, t, .03, 1.5) * vec3(.7, .7, .9) * .5 * step(.6, p.y);

  if (p.y > hz){
    // town and fairground stalls behind
    float town = hz + .03 + .03*step(.5, noise(vec2(p.x*24., 1.))) + .02*fbm(vec2(p.x*6., 2.));
    vec3 tc = vec3(.08, .05, .12);
    float lights = step(.85, hash12(floor(p*vec2(160., 220.)))) * (.6 + .4*sin(t*2. + hash12(floor(p*80.))*20.));
    tc += vec3(1., .7, .4) * lights * .5;
    col = mix(col, tc, smoothstep(.003, -.003, p.y - town));
    col += wheel(p, t);
  } else {
    // harbour water mirroring everything with ripples
    float depth = hz - p.y;
    vec2 r = vec2(p.x + .008*sin(p.y*180. + t*1.8)*(.5 + depth*5.), 2.*hz - p.y);
    vec3 refl = wheel(r, t);
    float town = hz + .03 + .03*step(.5, noise(vec2(r.x*24., 1.)));
    col = mix(vec3(.10, .06, .14), vec3(.02, .02, .06), smoothstep(0., .2, depth));
    col += refl * .45 * (1. - depth*2.5);
    col += vec3(.4, .25, .2) * smoothstep(.02, 0., abs(r.y - town)) * .2;
  }
  col += vec3(.25, .12, .2) * exp(-abs(p.y - hz)*14.) * .3;
  return col;
}
