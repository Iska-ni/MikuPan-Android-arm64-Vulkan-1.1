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

layout(location = 0) in vec4 in_var_TEXCOORD0;
layout(location = 1) in vec4 in_var_TEXCOORD1;
layout(location = 2) in vec2 in_var_TEXCOORD2;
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
    vec4 _80 = in_var_TEXCOORD0 * spvWorkaroundRowMajor(MikuPanUniforms.model);
    vec4 _82 = (_80 * spvWorkaroundRowMajor(MikuPanUniforms.view)) * spvWorkaroundRowMajor(MikuPanUniforms.projection);
    _82.z = 0.5 * (_82.z + _82.w);
    vec4 _96 = vec4(normalize(in_var_TEXCOORD1.xyz * spvWorkaroundRowMajor(MikuPanUniforms.normalMatrix)), 1.0);
    vec4 _99 = in_var_TEXCOORD0 * spvWorkaroundRowMajor(MikuPanUniforms.modelView);
    vec3 _245;
    if (MikuPanUniforms.uFlags0.w == 1)
    {
        vec3 _107 = normalize(_96.xyz);
        vec3 _112;
        _112 = LightBlock.uAmbient.xyz;
        for (int _115 = 0; _115 < LightBlock.uParCount.x; )
        {
            float _124 = dot(_107, LightBlock.uParDir[_115].xyz);
            float _129 = dot(_107, LightBlock.uParHalfway[_115].xyz);
            _112 = (_112 + (LightBlock.uParDiffuse[_115].xyz * (isnan(0.0) ? _124 : (isnan(_124) ? 0.0 : max(_124, 0.0))))) + (LightBlock.uParSpecular[_115].xyz * pow(isnan(0.0) ? _129 : (isnan(_129) ? 0.0 : max(_129, 0.0)), 4.0));
            _115++;
            continue;
        }
        vec3 _142;
        _142 = _112;
        vec3 _143;
        for (int _145 = 0; _145 < LightBlock.uPointCount.x; _142 = _143, _145++)
        {
            vec3 _156 = LightBlock.uPointPos[_145].xyz - _99.xyz;
            float _157 = dot(_156, _156);
            if (_157 <= 0.0)
            {
                _143 = _142;
                continue;
            }
            float _161 = inversesqrt(_157);
            float _163 = dot(_107, _156 * _161);
            float _168 = ((isnan(0.0) ? _163 : (isnan(_163) ? 0.0 : max(_163, 0.0))) * LightBlock.uPointPower[_145].x) * _161;
            float _169 = isnan(1.0) ? _168 : (isnan(_168) ? 1.0 : min(_168, 1.0));
            float _175 = _169 * _169;
            float _176 = _175 * _175;
            _143 = (_142 + (LightBlock.uPointDiffuse[_145].xyz * _169)) + (LightBlock.uPointSpecular[_145].xyz * (_176 * _176));
        }
        vec3 _184;
        _184 = _142;
        vec3 _185;
        for (int _187 = 0; _187 < LightBlock.uSpotCount.x; _184 = _185, _187++)
        {
            vec3 _198 = LightBlock.uSpotPos[_187].xyz - _99.xyz;
            float _199 = dot(_198, _198);
            if (_199 <= 0.0)
            {
                _185 = _184;
                continue;
            }
            float _203 = inversesqrt(_199);
            vec3 _204 = _198 * _203;
            float _209 = dot(_204, normalize(LightBlock.uSpotDir[_187].xyz));
            float _210 = isnan(0.0) ? _209 : (isnan(_209) ? 0.0 : max(_209, 0.0));
            float _211 = _210 * _210;
            float _214 = _211 - LightBlock.uSpotIntens[_187].x;
            float _219 = clamp((isnan(0.0) ? _214 : (isnan(_214) ? 0.0 : max(_214, 0.0))) * LightBlock.uSpotIntens[_187].y, 0.0, 1.0);
            if (_211 <= LightBlock.uSpotIntens[_187].x)
            {
                _185 = _184;
                continue;
            }
            float _223 = dot(_107, _204);
            float _228 = ((isnan(0.0) ? _223 : (isnan(_223) ? 0.0 : max(_223, 0.0))) * LightBlock.uSpotPower[_187].x) * _203;
            float _229 = isnan(1.0) ? _228 : (isnan(_228) ? 1.0 : min(_228, 1.0));
            float _236 = _229 * _229;
            float _237 = _236 * _236;
            _185 = (_184 + ((LightBlock.uSpotDiffuse[_187].xyz * _229) * _219)) + ((LightBlock.uSpotSpecular[_187].xyz * (_237 * _237)) * _219);
        }
        _245 = _184;
    }
    else
    {
        _245 = vec3(0.0);
    }
    gl_Position = _82;
    out_var_TEXCOORD0 = in_var_TEXCOORD2;
    out_var_TEXCOORD1 = _96;
    out_var_TEXCOORD2 = _99;
    out_var_TEXCOORD3 = _80;
    out_var_TEXCOORD4 = vec3(0.0);
    out_var_TEXCOORD5 = _245;
    gl_Position.z = 2.0 * gl_Position.z - gl_Position.w;
}

