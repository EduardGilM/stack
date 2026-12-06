// title: Eclipse total
// La Luna se desliza lentamente delante del Sol: el cielo se oscurece, aparecen
// las estrellas, la corona se despliega y un anillo de luz rodea el horizonte;
// después la luz vuelve. Ciclo de unos dos minutos.

vec3 scene(vec2 p, float t, vec2 cell){
  vec2 sc = vec2(.05, .64);
  float R = .075;
  // moon offset lingers near totality (cubic of a sine)
  float s = sin(t*TAU/120. - 1.2);
  vec2 mc = sc + vec2(.36*s*s*s, -.05*s*s*s);
  float cover = clamp(1. - length(mc - sc)/(2.*R), 0., 1.);
  float dark = smoothstep(.55, .98, cover);

  // sky: daylight blue fading to deep twilight navy
  vec3 day = mix(vec3(.62, .76, .90), vec3(.30, .50, .80), smoothstep(.3, 1., p.y));
  vec3 night = mix(vec3(.10, .10, .20), vec3(.02, .03, .08), smoothstep(.3, 1., p.y));
  vec3 col = mix(day, night, dark);
  // 360° sunset glow along the horizon during totality
  col += vec3(1., .5, .25) * exp(-(p.y - .3)*7.) * smoothstep(.29, .32, p.y) * dark * .45;
  col += sparkle(cell, t, .015, 1.) * vec3(.9, .9, 1.) * dark * step(.4, p.y) * .8;

  vec2 d = p - sc;
  float r = length(d);
  float ang = atan(d.y, d.x);
  // soft daylight glow around the sun
  col += vec3(1., .95, .8) * exp(-r*9.) * (1. - dark) * .6;
  // corona: pearly streamers that slowly breathe
  float streamers = fbm(vec2(ang*3., t*.03)) * .7 + .3*fbm(vec2(ang*9., 3. + t*.05));
  float corona = exp(-max(r - R, 0.)*(14. - 6.*streamers)) * (.6 + .6*streamers);
  col += vec3(.85, .9, 1.) * corona * dark * .9;

  // sun disc minus moon disc
  float sun = smoothstep(R + .004, R - .004, r);
  float moon = smoothstep(R + .003, R - .002, length(p - mc));
  col = mix(col, vec3(1., .97, .88), sun * (1. - moon));
  // diamond ring: the last bead of sunlight at the limb
  vec2 limb = sc + normalize(sc - mc + 1e-4) * R;
  col += vec3(1., .95, .85) * exp(-length(p - limb)*60.) * smoothstep(.8, .97, cover) * (1. - smoothstep(.985, 1., cover)) * 1.5;
  // the new moon is only visible as a dark disc against the sun or its corona
  col = mix(col, vec3(.01, .01, .02), moon * clamp(sun + dark, 0., 1.));

  // landscape: layered hills in penumbra with a lake
  float h1 = .36 + .05*fbm(vec2(p.x*2., 1.));
  float h2 = .30 + .06*fbm(vec2(p.x*3.5, 4.));
  vec3 far = mix(vec3(.35, .45, .55), vec3(.07, .08, .14), dark);
  vec3 near = mix(vec3(.15, .25, .18), vec3(.02, .03, .05), dark);
  col = mix(col, far, smoothstep(h1 + .004, h1 - .004, p.y));
  col = mix(col, near, smoothstep(h2 + .004, h2 - .004, p.y));
  if (p.y < .18){
    vec3 lake = mix(vec3(.30, .45, .60), vec3(.05, .05, .12), dark);
    lake += vec3(1., .5, .25) * dark * .12 * smoothstep(.0, .18, p.y);
    lake *= .9 + .1*noise(vec2(p.x*20., p.y*80. + t*.5));
    col = mix(col, lake, smoothstep(.18, .17, p.y + .01*fbm(vec2(p.x*6., 2.))));
  }
  return col;
}
