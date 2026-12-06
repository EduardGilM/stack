// title: Tulipanes y molino
// Un molino holandés gira sus aspas con el viento; las ráfagas recorren el campo
// de tulipanes como olas de brillo, las sombras de las nubes pasan por encima y
// los tulipanes de delante se doblan al paso del aire.

vec3 stripeColor(float i){
  float k = mod(i, 6.);
  if (k < 1.) return vec3(.90, .18, .22);  // rojo
  if (k < 2.) return vec3(.97, .78, .18);  // amarillo
  if (k < 3.) return vec3(.93, .45, .62);  // rosa
  if (k < 4.) return vec3(.95, .93, .88);  // blanco
  if (k < 5.) return vec3(.55, .28, .68);  // morado
  return vec3(.97, .50, .18);              // naranja
}

// travelling wind: a wave that sweeps across the field from right to left
float gustAt(float x, float z, float t){
  float g = sin(x*1.6 + z*.25 + t*1.1) * .5 + .5;
  return smoothstep(.55, 1., g) * (.6 + .4*sin(t*.23));
}

vec3 scene(vec2 p, float t, vec2 cell){
  float hz = .5;

  // sky and clouds blown by the same wind
  vec3 col = mix(vec3(.78, .88, .96), vec3(.38, .62, .90), smoothstep(hz, 1., p.y));
  float cl = fbm(vec2(p.x*1.4 + t*.06, p.y*3.2));
  col = mix(col, vec3(1.), smoothstep(.55, .75, cl) * smoothstep(hz + .05, hz + .2, p.y) * .9);

  // soft distant tree line
  float tl = hz + .018 + .02*fbm(vec2(p.x*12., 0.));
  col = mix(col, vec3(.32, .45, .38), smoothstep(tl + .004, tl - .004, p.y));

  // windmill on the horizon
  vec2 m = p - vec2(uAspect*.22, hz);
  float body = max(sdBox(m - vec2(0., .12), vec2(.055, .12)), abs(m.x) - .055 + m.y*.13);
  float cap  = sdEllipse(m - vec2(0., .25), vec2(.05, .035));
  float gallery = sdBox(m - vec2(0., .08), vec2(.075, .006));
  col = mix(col, vec3(.30, .20, .17), fill(min(min(body, cap), gallery)));
  col = mix(col, vec3(.14, .10, .08), fill(sdBox(m - vec2(0., .025), vec2(.012, .025))));
  vec2 hub = m - vec2(-.01, .25);
  vec2 s = rot(-t*.9) * hub;                       // turns steadily with the wind
  float seg = TAU/4.;
  float a = mod(atan(s.y, s.x) + seg*.5, seg) - seg*.5;
  vec2 bl = length(s) * vec2(cos(a), sin(a));       // blade-local coordinates
  float stock = sdBox(bl - vec2(.12, 0.), vec2(.12, .004));
  float sail  = sdBox(bl - vec2(.14, .018), vec2(.095, .016));
  float lattice = max(step(.75, fract(bl.x*55.)), step(.7, fract(bl.y*60.)));
  col = mix(col, mix(vec3(.92, .89, .82), vec3(.45, .35, .3), lattice*.6), fill(sail));
  col = mix(col, vec3(.25, .17, .12), fill(min(stock, sdCircle(hub, .013))));

  // tulip field in perspective
  if (p.y < hz){
    float z = 1. / (hz - p.y + .025);                       // depth
    float wx = p.x * z * .32;                               // world x (stripes)
    float g = gustAt(wx, z, t);
    float f = fract(wx);
    vec3 flower = stripeColor(floor(wx) + 60.);
    vec3 green = vec3(.22, .45, .18);
    float bloom = smoothstep(.10, .2, f) * smoothstep(.9, .8, f);
    // stems show more where the gust bends the flowers
    bloom *= 1. - .35*g*smoothstep(30., 6., z);
    col = mix(green, flower, bloom);
    col *= .92 + .22*g;                                    // bright sheen as the wind passes
    // cloud shadows sliding over the field
    float sh = fbm(vec2(wx*.12 + t*.05, z*.06));
    col *= mix(1., .72, smoothstep(.5, .68, sh));
    col = mix(col, vec3(.72, .80, .86), smoothstep(8., 40., z)*.6);   // haze
  }

  // foreground tulips that bend with the gusts
  float base = -.02;
  for (int i = 0; i < 16; i++){
    float fi = float(i);
    float x = (fi + .5)/16.*uAspect - uAspect*.5 + (hash11(fi*3.1) - .5)*.08;
    float h = .13 + .07*hash11(fi*7.7);
    float g = gustAt(x*3., 3., t);
    float lean = .05*sin(t*1.3 + fi*1.9) + .22*g;
    vec2 tip = vec2(x - lean*h, base + h*(1. - .25*lean*lean));
    float stem = sdSeg(p, vec2(x, base), tip) - .004;
    vec2 q = rot(lean) * (p - tip - vec2(0., .02));
    float cup = sdEllipse(q, vec2(.022, .03));
    cup = max(cup, -sdEllipse(q - vec2(0., .035), vec2(.009, .012)));   // notch between petals
    vec3 c = stripeColor(floor(fi*1.7));
    col = mix(col, vec3(.16, .38, .14), fill(stem));
    col = mix(col, c*(.85 + .25*smoothstep(-.03, .03, q.x + q.y)), fill(cup));
  }

  col += sparkle(cell, t, .006, 2.) * step(p.y, hz) * .25;
  return col;
}
