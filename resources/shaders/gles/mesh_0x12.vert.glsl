#version 320 es

layout(binding = 0, std140) uniform type_MikuPanUniforms
{
    layout(row_major) mat4 model;
    layout(row_major) mat4 view;
    layout(row_major) mat4 projection;
    layout(row_major) mat4 mvp;
    layout(row_major) mat4 modelView;
    layout(row_major) mat4 viewProj;
    layout(row_major) mat4 uShadowMatrix;
    layout(row_major) mat4 uWorldClipView;
    layout(row_major) mat3 normalMatrix;
    layout(row_major) mat3 viewNormalMatrix;
    vec4 uColor;
    vec4 uFog;
    vec4 uFogColor;
    vec4 uShadowSize;
    vec4 uTextureSize;
    vec4 uOutputSize;
    vec4 uPhotoNegativeContentRect;
    vec4 uPhotoNegativeRect;
    vec4 uFramebufferUvOffset;
    vec4 uFramebufferUvScale;
    vec4 uFramebufferContentUvMax;
    vec4 uRenderSize;
    vec4 uParams0;
    vec4 uCrt0;
    vec4 uCrt1;
    vec4 uCrt2;
    vec4 uCrt3;
    vec4 uParams1;
    vec4 uPs2Feedback;
    vec4 uScreenNegative;
    ivec4 uFlags0;
    ivec4 uFlags1;
    ivec4 uFlags2;
    ivec4 uPadFlags;
    vec4 uHdrOutput;
    ivec4 uFlags3;
} MikuPanUniforms;

layout(binding = 1, std140) uniform type_LightBlock
{
    vec4 uAmbient;
    ivec4 uParCount;
    vec4 uParDir[3];
    vec4 uParDiffuse[3];
    vec4 uParSpecular[3];
    vec4 uParHalfway[3];
    ivec4 uPointCount;
    vec4 uPointPos[3];
    vec4 uPointDiffuse[3];
    vec4 uPointSpecular[3];
    vec4 uPointPower[3];
    ivec4 uSpotCount;
    vec4 uSpotPos[3];
    vec4 uSpotDir[3];
    vec4 uSpotDiffuse[3];
    vec4 uSpotSpecular[3];
    vec4 uSpotPower[3];
    vec4 uSpotIntens[3];
    vec4 uMaterialAlpha;
} LightBlock;

layout(binding = 2, std140) uniform type_MaterialBlock
{
    vec4 uMatAmbient;
    vec4 uMatDiffuse;
    vec4 uMatSpecular;
    vec4 uMatEmission;
} MaterialBlock;

layout(location = 0) in vec3 in_var_TEXCOORD0;
layout(location = 1) in vec3 in_var_TEXCOORD1;
layout(location = 2) in vec2 in_var_TEXCOORD2;
layout(location = 3) in vec3 in_var_TEXCOORD3;
layout(location = 0) out vec2 out_var_TEXCOORD0;
layout(location = 1) out vec4 out_var_TEXCOORD1;
layout(location = 2) out vec4 out_var_TEXCOORD2;
layout(location = 3) out vec4 out_var_TEXCOORD3;
layout(location = 4) out vec3 out_var_TEXCOORD4;
layout(location = 5) out vec3 out_var_TEXCOORD5;

highp mat4 spvWorkaroundRowMajor(highp mat4 wrap) { return wrap; }
mediump mat4 spvWorkaroundRowMajorMP(mediump mat4 wrap) { return wrap; }
highp mat3 spvWorkaroundRowMajor(highp mat3 wrap) { return wrap; }
mediump mat3 spvWorkaroundRowMajorMP(mediump mat3 wrap) { return wrap; }

void main()
{
    vec4 _79 = vec4(in_var_TEXCOORD0, 1.0);
    vec4 _86 = _79 * spvWorkaroundRowMajor(MikuPanUniforms.model);
    vec4 _88 = (_86 * spvWorkaroundRowMajor(MikuPanUniforms.view)) * spvWorkaroundRowMajor(MikuPanUniforms.projection);
    _88.z = 0.5 * (_88.z + _88.w);
    vec4 _101 = vec4(normalize(in_var_TEXCOORD1 * spvWorkaroundRowMajor(MikuPanUniforms.normalMatrix)), 1.0);
    vec4 _104 = _79 * spvWorkaroundRowMajor(MikuPanUniforms.modelView);
    vec3 _251;
    if (MikuPanUniforms.uFlags0.w == 1)
    {
        vec3 _112 = normalize(_101.xyz);
        vec3 _118;
        _118 = in_var_TEXCOORD3 + LightBlock.uAmbient.xyz;
        for (int _121 = 0; _121 < LightBlock.uParCount.x; )
        {
            float _130 = dot(_112, LightBlock.uParDir[_121].xyz);
            float _135 = dot(_112, LightBlock.uParHalfway[_121].xyz);
            _118 = (_118 + (LightBlock.uParDiffuse[_121].xyz * (isnan(0.0) ? _130 : (isnan(_130) ? 0.0 : max(_130, 0.0))))) + (LightBlock.uParSpecular[_121].xyz * pow(isnan(0.0) ? _135 : (isnan(_135) ? 0.0 : max(_135, 0.0)), 4.0));
            _121++;
            continue;
        }
        vec3 _148;
        _148 = _118;
        vec3 _149;
        for (int _151 = 0; _151 < LightBlock.uPointCount.x; _148 = _149, _151++)
        {
            vec3 _162 = LightBlock.uPointPos[_151].xyz - _104.xyz;
            float _163 = dot(_162, _162);
            if (_163 <= 0.0)
            {
                _149 = _148;
                continue;
            }
            float _167 = inversesqrt(_163);
            float _169 = dot(_112, _162 * _167);
            float _174 = ((isnan(0.0) ? _169 : (isnan(_169) ? 0.0 : max(_169, 0.0))) * LightBlock.uPointPower[_151].x) * _167;
            float _175 = isnan(1.0) ? _174 : (isnan(_174) ? 1.0 : min(_174, 1.0));
            float _181 = _175 * _175;
            float _182 = _181 * _181;
            _149 = (_148 + (LightBlock.uPointDiffuse[_151].xyz * _175)) + (LightBlock.uPointSpecular[_151].xyz * (_182 * _182));
        }
        vec3 _190;
        _190 = _148;
        vec3 _191;
        for (int _193 = 0; _193 < LightBlock.uSpotCount.x; _190 = _191, _193++)
        {
            vec3 _204 = LightBlock.uSpotPos[_193].xyz - _104.xyz;
            float _205 = dot(_204, _204);
            if (_205 <= 0.0)
            {
                _191 = _190;
                continue;
            }
            float _209 = inversesqrt(_205);
            vec3 _210 = _204 * _209;
            float _215 = dot(_210, normalize(LightBlock.uSpotDir[_193].xyz));
            float _216 = isnan(0.0) ? _215 : (isnan(_215) ? 0.0 : max(_215, 0.0));
            float _217 = _216 * _216;
            float _220 = _217 - LightBlock.uSpotIntens[_193].x;
            float _225 = clamp((isnan(0.0) ? _220 : (isnan(_220) ? 0.0 : max(_220, 0.0))) * LightBlock.uSpotIntens[_193].y, 0.0, 1.0);
            if (_217 <= LightBlock.uSpotIntens[_193].x)
            {
                _191 = _190;
                continue;
            }
            float _229 = dot(_112, _210);
            float _234 = ((isnan(0.0) ? _229 : (isnan(_229) ? 0.0 : max(_229, 0.0))) * LightBlock.uSpotPower[_193].x) * _209;
            float _235 = isnan(1.0) ? _234 : (isnan(_234) ? 1.0 : min(_234, 1.0));
            float _242 = _235 * _235;
            float _243 = _242 * _242;
            _191 = (_190 + ((LightBlock.uSpotDiffuse[_193].xyz * _235) * _225)) + ((LightBlock.uSpotSpecular[_193].xyz * (_243 * _243)) * _225);
        }
        _251 = _190;
    }
    else
    {
        _251 = vec3(0.0);
    }
    gl_Position = _88;
    out_var_TEXCOORD0 = in_var_TEXCOORD2;
    out_var_TEXCOORD1 = _101;
    out_var_TEXCOORD2 = _104;
    out_var_TEXCOORD3 = _86;
    out_var_TEXCOORD4 = in_var_TEXCOORD3;
    out_var_TEXCOORD5 = _251;
    gl_Position.z = 2.0 * gl_Position.z - gl_Position.w;
}

