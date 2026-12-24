#version 320 es
precision mediump float;
precision highp int;

layout(binding = 0, std140) uniform type_MikuPanUniforms
{
    layout(row_major) highp mat4 model;
    layout(row_major) highp mat4 view;
    layout(row_major) highp mat4 projection;
    layout(row_major) highp mat4 mvp;
    layout(row_major) highp mat4 modelView;
    layout(row_major) highp mat4 viewProj;
    layout(row_major) highp mat4 uShadowMatrix;
    layout(row_major) highp mat4 uWorldClipView;
    layout(row_major) highp mat3 normalMatrix;
    layout(row_major) highp mat3 viewNormalMatrix;
    highp vec4 uColor;
    highp vec4 uFog;
    highp vec4 uFogColor;
    highp vec4 uShadowSize;
    highp vec4 uTextureSize;
    highp vec4 uOutputSize;
    highp vec4 uPhotoNegativeContentRect;
    highp vec4 uPhotoNegativeRect;
    highp vec4 uFramebufferUvOffset;
    highp vec4 uFramebufferUvScale;
    highp vec4 uFramebufferContentUvMax;
    highp vec4 uRenderSize;
    highp vec4 uParams0;
    highp vec4 uCrt0;
    highp vec4 uCrt1;
    highp vec4 uCrt2;
    highp vec4 uCrt3;
    highp vec4 uParams1;
    highp vec4 uPs2Feedback;
    highp vec4 uScreenNegative;
    ivec4 uFlags0;
    ivec4 uFlags1;
    ivec4 uFlags2;
    ivec4 uPadFlags;
    highp vec4 uHdrOutput;
    ivec4 uFlags3;
} MikuPanUniforms;

layout(binding = 1, std140) uniform type_LightBlock
{
    highp vec4 uAmbient;
    ivec4 uParCount;
    highp vec4 uParDir[3];
    highp vec4 uParDiffuse[3];
    highp vec4 uParSpecular[3];
    highp vec4 uParHalfway[3];
    ivec4 uPointCount;
    highp vec4 uPointPos[3];
    highp vec4 uPointDiffuse[3];
    highp vec4 uPointSpecular[3];
    highp vec4 uPointPower[3];
    ivec4 uSpotCount;
    highp vec4 uSpotPos[3];
    highp vec4 uSpotDir[3];
    highp vec4 uSpotDiffuse[3];
    highp vec4 uSpotSpecular[3];
    highp vec4 uSpotPower[3];
    highp vec4 uSpotIntens[3];
    highp vec4 uMaterialAlpha;
} LightBlock;

layout(binding = 2, std140) uniform type_MaterialBlock
{
    highp vec4 uMatAmbient;
    highp vec4 uMatDiffuse;
    highp vec4 uMatSpecular;
    highp vec4 uMatEmission;
} MaterialBlock;

uniform highp sampler2D SPIRV_Cross_CombineduTextureuTextureSampler;
uniform highp sampler2D SPIRV_Cross_CombineduAuxTextureuAuxTextureSampler;

layout(location = 0) in highp vec2 in_var_TEXCOORD0;
layout(location = 2) in highp vec4 in_var_TEXCOORD2;
layout(location = 0) out highp vec4 out_var_SV_Target0;

void main()
{
    highp vec4 _119 = texture(SPIRV_Cross_CombineduTextureuTextureSampler, in_var_TEXCOORD0);
    highp vec4 _120 = _119 * in_var_TEXCOORD2;
    highp vec3 _121 = _120.xyz;
    highp vec3 _179;
    do
    {
        if (MikuPanUniforms.uPadFlags.x == 0)
        {
            _179 = _121;
            break;
        }
        highp float _131 = clamp(MikuPanUniforms.uPs2Feedback.x, 0.0, 1.0);
        if (_131 <= 0.001000000047497451305389404296875)
        {
            _179 = _121;
            break;
        }
        highp vec3 _163;
        if (MikuPanUniforms.uPadFlags.y != 0)
        {
            highp float _143 = clamp(MikuPanUniforms.uPs2Feedback.w * _131, 0.0, 0.20000000298023223876953125);
            highp vec3 _162;
            if (_143 > 9.9999997473787516355514526367188e-05)
            {
                highp vec2 _154 = (vec2(1.0) / mix(mix(max(MikuPanUniforms.uTextureSize.xy, vec2(1.0)), vec2(1.0), isnan(MikuPanUniforms.uTextureSize.xy)), MikuPanUniforms.uTextureSize.xy, isnan(vec2(1.0)))) * 0.5;
                _162 = mix(_121, texture(SPIRV_Cross_CombineduAuxTextureuAuxTextureSampler, clamp(in_var_TEXCOORD0, _154, vec2(1.0) - _154)).xyz, vec3(_143));
            }
            else
            {
                _162 = _121;
            }
            _163 = _162;
        }
        else
        {
            _163 = _121;
        }
        highp vec3 _170 = mix(_163, _163 * _163, vec3(clamp(MikuPanUniforms.uPs2Feedback.y * _131, 0.0, 1.0)));
        _179 = mix(vec3(dot(_170, vec3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625))), _170, vec3(mix(1.0, clamp(MikuPanUniforms.uPs2Feedback.z, 0.5, 1.5), _131)));
        break;
    } while(false);
    bool _188;
    if (MikuPanUniforms.uFlags1.w != 0)
    {
        _188 = MikuPanUniforms.uCrt0.x > 0.001000000047497451305389404296875;
    }
    else
    {
        _188 = false;
    }
    highp vec3 _586;
    if (_188)
    {
        highp vec3 _580;
        do
        {
            highp vec2 _196 = (in_var_TEXCOORD0 * 2.0) - vec2(1.0);
            highp vec2 _208 = (((_196 * (1.0 + (MikuPanUniforms.uCrt0.y * dot(_196, _196)))) * (1.0 + MikuPanUniforms.uCrt0.z)) * 0.5) + vec2(0.5);
            highp float _209 = _208.x;
            bool _215;
            if (!(_209 < 0.0))
            {
                _215 = _208.y < 0.0;
            }
            else
            {
                _215 = true;
            }
            bool _220;
            if (!_215)
            {
                _220 = _209 > 1.0;
            }
            else
            {
                _220 = true;
            }
            bool _226;
            if (!_220)
            {
                _226 = _208.y > 1.0;
            }
            else
            {
                _226 = true;
            }
            if (_226)
            {
                _580 = vec3(0.0);
                break;
            }
            highp float _238;
            highp vec2 _242;
            highp vec2 _244;
            highp vec2 _245;
            highp vec2 _259;
            highp vec2 _233 = vec2(1.0) / mix(mix(max(MikuPanUniforms.uTextureSize.xy, vec2(1.0)), vec2(1.0), isnan(MikuPanUniforms.uTextureSize.xy)), MikuPanUniforms.uTextureSize.xy, isnan(vec2(1.0)));
            highp vec3 _383;
            do
            {
                _238 = _233.x;
                highp float _239 = MikuPanUniforms.uCrt2.z * _238;
                _242 = vec2(_239, 0.0);
                _244 = _233 * 0.5;
                _245 = vec2(1.0) - _244;
                highp vec4 _248 = texture(SPIRV_Cross_CombineduTextureuTextureSampler, clamp(_208 + _242, _244, _245));
                highp vec4 _254 = texture(SPIRV_Cross_CombineduTextureuTextureSampler, clamp(_208, _244, _245));
                _259 = vec2(-_239, 0.0);
                highp vec4 _263 = texture(SPIRV_Cross_CombineduTextureuTextureSampler, clamp(_208 + _259, _244, _245));
                highp vec3 _265 = vec3(_248.x, _254.y, _263.z);
                highp float _268 = clamp(MikuPanUniforms.uCrt2.w, 0.0, 1.0);
                if (_268 <= 0.001000000047497451305389404296875)
                {
                    _383 = _265;
                    break;
                }
                highp vec2 _275 = _233 * (isnan(0.0) ? MikuPanUniforms.uCrt3.x : (isnan(MikuPanUniforms.uCrt3.x) ? 0.0 : max(MikuPanUniforms.uCrt3.x, 0.0)));
                highp float _277 = _275.x;
                highp vec2 _279 = _208 + vec2(_277, 0.0);
                highp vec2 _305 = _208 + vec2(-_277, 0.0);
                highp float _329 = _275.y;
                highp vec2 _331 = _208 + vec2(0.0, _329);
                highp vec2 _357 = _208 + vec2(0.0, -_329);
                highp vec3 _382 = mix(_265, ((((_265 * 0.4000000059604644775390625) + (vec3(texture(SPIRV_Cross_CombineduTextureuTextureSampler, clamp(_279 + _242, _244, _245)).x, texture(SPIRV_Cross_CombineduTextureuTextureSampler, clamp(_279, _244, _245)).y, texture(SPIRV_Cross_CombineduTextureuTextureSampler, clamp(_279 + _259, _244, _245)).z) * 0.20000000298023223876953125)) + (vec3(texture(SPIRV_Cross_CombineduTextureuTextureSampler, clamp(_305 + _242, _244, _245)).x, texture(SPIRV_Cross_CombineduTextureuTextureSampler, clamp(_305, _244, _245)).y, texture(SPIRV_Cross_CombineduTextureuTextureSampler, clamp(_305 + _259, _244, _245)).z) * 0.20000000298023223876953125)) + (vec3(texture(SPIRV_Cross_CombineduTextureuTextureSampler, clamp(_331 + _242, _244, _245)).x, texture(SPIRV_Cross_CombineduTextureuTextureSampler, clamp(_331, _244, _245)).y, texture(SPIRV_Cross_CombineduTextureuTextureSampler, clamp(_331 + _259, _244, _245)).z) * 0.100000001490116119384765625)) + (vec3(texture(SPIRV_Cross_CombineduTextureuTextureSampler, clamp(_357 + _242, _244, _245)).x, texture(SPIRV_Cross_CombineduTextureuTextureSampler, clamp(_357, _244, _245)).y, texture(SPIRV_Cross_CombineduTextureuTextureSampler, clamp(_357 + _259, _244, _245)).z) * 0.100000001490116119384765625), vec3(_268));
                _383 = _382;
                break;
            } while(false);
            highp vec2 _385 = _208 + vec2(_238, 0.0);
            highp vec2 _409 = _208 + vec2(-_238, 0.0);
            highp float _432 = _233.y;
            highp vec2 _434 = _208 + vec2(0.0, _432);
            highp vec2 _459 = _208 + vec2(0.0, -_432);
            highp vec3 _488 = mix(_383, (((vec3(texture(SPIRV_Cross_CombineduTextureuTextureSampler, clamp(_385 + _242, _244, _245)).x, texture(SPIRV_Cross_CombineduTextureuTextureSampler, clamp(_385, _244, _245)).y, texture(SPIRV_Cross_CombineduTextureuTextureSampler, clamp(_385 + _259, _244, _245)).z) + vec3(texture(SPIRV_Cross_CombineduTextureuTextureSampler, clamp(_409 + _242, _244, _245)).x, texture(SPIRV_Cross_CombineduTextureuTextureSampler, clamp(_409, _244, _245)).y, texture(SPIRV_Cross_CombineduTextureuTextureSampler, clamp(_409 + _259, _244, _245)).z)) + vec3(texture(SPIRV_Cross_CombineduTextureuTextureSampler, clamp(_434 + _242, _244, _245)).x, texture(SPIRV_Cross_CombineduTextureuTextureSampler, clamp(_434, _244, _245)).y, texture(SPIRV_Cross_CombineduTextureuTextureSampler, clamp(_434 + _259, _244, _245)).z)) + vec3(texture(SPIRV_Cross_CombineduTextureuTextureSampler, clamp(_459 + _242, _244, _245)).x, texture(SPIRV_Cross_CombineduTextureuTextureSampler, clamp(_459, _244, _245)).y, texture(SPIRV_Cross_CombineduTextureuTextureSampler, clamp(_459 + _259, _244, _245)).z)) * 0.25, vec3(clamp(MikuPanUniforms.uCrt3.w, 0.0, 1.0))) * in_var_TEXCOORD2.xyz;
            highp float _520 = mix(mix(max(MikuPanUniforms.uOutputSize.xy, vec2(1.0)), vec2(1.0), isnan(MikuPanUniforms.uOutputSize.xy)), MikuPanUniforms.uOutputSize.xy, isnan(vec2(1.0))).x / (isnan(1.0) ? MikuPanUniforms.uTextureSize.x : (isnan(MikuPanUniforms.uTextureSize.x) ? 1.0 : max(MikuPanUniforms.uTextureSize.x, 1.0)));
            highp float _527 = (gl_FragCoord.x / (isnan(1.0) ? _520 : (isnan(_520) ? 1.0 : max(_520, 1.0)))) * (isnan(0.00999999977648258209228515625) ? MikuPanUniforms.uCrt1.w : (isnan(MikuPanUniforms.uCrt1.w) ? 0.00999999977648258209228515625 : max(MikuPanUniforms.uCrt1.w, 0.00999999977648258209228515625)));
            highp float _528 = _527 - 3.0 * trunc(_527 / 3.0);
            highp vec3 _536;
            if (_528 < 1.0)
            {
                _536 = vec3(1.0, 0.7200000286102294921875, 0.7200000286102294921875);
            }
            else
            {
                _536 = mix(vec3(0.7200000286102294921875, 0.7200000286102294921875, 1.0), vec3(0.7200000286102294921875, 1.0, 0.7200000286102294921875), bvec3(_528 < 2.0));
            }
            highp vec3 _579 = ((((_488 * (1.0 - (clamp(MikuPanUniforms.uCrt0.w, 0.0, 1.0) * pow(0.5 + (0.5 * cos(((_208.y * (isnan(1.0) ? MikuPanUniforms.uTextureSize.y : (isnan(MikuPanUniforms.uTextureSize.y) ? 1.0 : max(MikuPanUniforms.uTextureSize.y, 1.0)))) * (isnan(0.00999999977648258209228515625) ? MikuPanUniforms.uCrt1.x : (isnan(MikuPanUniforms.uCrt1.x) ? 0.00999999977648258209228515625 : max(MikuPanUniforms.uCrt1.x, 0.00999999977648258209228515625)))) * 6.283185482025146484375)), isnan(0.00999999977648258209228515625) ? MikuPanUniforms.uCrt1.y : (isnan(MikuPanUniforms.uCrt1.y) ? 0.00999999977648258209228515625 : max(MikuPanUniforms.uCrt1.y, 0.00999999977648258209228515625)))))) * mix(vec3(1.0), _536, vec3(clamp(MikuPanUniforms.uCrt1.z, 0.0, 1.0)))) * (1.0 - (smoothstep(clamp(MikuPanUniforms.uCrt2.y, 0.00999999977648258209228515625, 2.0), 1.35000002384185791015625, length((_208 * 2.0) - vec2(1.0))) * clamp(MikuPanUniforms.uCrt2.x, 0.0, 1.0)))) + vec3((fract(sin(dot(floor(gl_FragCoord.xy) + vec2(MikuPanUniforms.uParams1.x * 47.0, MikuPanUniforms.uParams1.x * 13.0), vec2(127.09999847412109375, 311.70001220703125))) * 43758.546875) - 0.5) * MikuPanUniforms.uCrt3.y)) * (1.0 + (sin(MikuPanUniforms.uParams1.x * 75.0) * MikuPanUniforms.uCrt3.z));
            _580 = _579;
            break;
        } while(false);
        _586 = mix(_179, _580, vec3(clamp(MikuPanUniforms.uCrt0.x, 0.0, 1.0)));
    }
    else
    {
        _586 = _179;
    }
    highp vec3 _599;
    if (MikuPanUniforms.uFlags2.x != 0)
    {
        _599 = vec3(((_586.x + _586.y) + _586.z) * 0.3333333432674407958984375);
    }
    else
    {
        _599 = _586;
    }
    highp vec3 _693;
    if (MikuPanUniforms.uFlags2.y != 0)
    {
        bool _618;
        if (in_var_TEXCOORD0.x >= MikuPanUniforms.uPhotoNegativeContentRect.x)
        {
            _618 = in_var_TEXCOORD0.y >= MikuPanUniforms.uPhotoNegativeContentRect.y;
        }
        else
        {
            _618 = false;
        }
        bool _624;
        if (_618)
        {
            _624 = in_var_TEXCOORD0.x <= MikuPanUniforms.uPhotoNegativeContentRect.z;
        }
        else
        {
            _624 = false;
        }
        bool _632;
        if (_624)
        {
            _632 = in_var_TEXCOORD0.y <= MikuPanUniforms.uPhotoNegativeContentRect.w;
        }
        else
        {
            _632 = false;
        }
        bool _643;
        if (in_var_TEXCOORD0.x >= MikuPanUniforms.uPhotoNegativeRect.x)
        {
            _643 = in_var_TEXCOORD0.y >= MikuPanUniforms.uPhotoNegativeRect.y;
        }
        else
        {
            _643 = false;
        }
        bool _649;
        if (_643)
        {
            _649 = in_var_TEXCOORD0.x <= MikuPanUniforms.uPhotoNegativeRect.z;
        }
        else
        {
            _649 = false;
        }
        bool _657;
        if (_649)
        {
            _657 = in_var_TEXCOORD0.y <= MikuPanUniforms.uPhotoNegativeRect.w;
        }
        else
        {
            _657 = false;
        }
        bool _661;
        if (_632)
        {
            _661 = !_657;
        }
        else
        {
            _661 = false;
        }
        highp vec3 _692;
        if (_661)
        {
            highp vec3 _687;
            if (MikuPanUniforms.uFlags2.z != 0)
            {
                highp vec2 _676 = MikuPanUniforms.uPhotoNegativeContentRect.zw - MikuPanUniforms.uPhotoNegativeContentRect.xy;
                _687 = texture(SPIRV_Cross_CombineduAuxTextureuAuxTextureSampler, clamp((in_var_TEXCOORD0 - MikuPanUniforms.uPhotoNegativeContentRect.xy) / mix(mix(max(_676, vec2(9.9999997473787516355514526367188e-05)), vec2(9.9999997473787516355514526367188e-05), isnan(_676)), _676, isnan(vec2(9.9999997473787516355514526367188e-05))), vec2(0.0), vec2(1.0))).xyz * in_var_TEXCOORD2.xyz;
            }
            else
            {
                _687 = _599;
            }
            _692 = mix(_599, clamp(vec3(0.3764705955982208251953125) - _687, vec3(0.0), vec3(1.0)), vec3(clamp(MikuPanUniforms.uParams1.y, 0.0, 1.0)));
        }
        else
        {
            _692 = _599;
        }
        _693 = _692;
    }
    else
    {
        _693 = _599;
    }
    highp vec3 _707;
    if (MikuPanUniforms.uScreenNegative.w > 0.001000000047497451305389404296875)
    {
        _707 = mix(_693, clamp(MikuPanUniforms.uScreenNegative.xyz - _693, vec3(0.0), vec3(1.0)), vec3(clamp(MikuPanUniforms.uScreenNegative.w, 0.0, 1.0)));
    }
    else
    {
        _707 = _693;
    }
    highp vec3 _716 = (((_707 * MikuPanUniforms.uParams0.z) - vec3(0.5)) * (isnan(0.0) ? MikuPanUniforms.uParams1.z : (isnan(MikuPanUniforms.uParams1.z) ? 0.0 : max(MikuPanUniforms.uParams1.z, 0.0)))) + vec3(0.5);
    highp vec3 _723 = pow(mix(mix(max(_716, vec3(0.0)), vec3(0.0), isnan(_716)), _716, isnan(vec3(0.0))), vec3(1.0 / (isnan(0.00999999977648258209228515625) ? MikuPanUniforms.uParams0.w : (isnan(MikuPanUniforms.uParams0.w) ? 0.00999999977648258209228515625 : max(MikuPanUniforms.uParams0.w, 0.00999999977648258209228515625)))));
    highp vec3 _744;
    do
    {
        highp vec3 _726 = mix(mix(max(_723, vec3(0.0)), vec3(0.0), isnan(_723)), _723, isnan(vec3(0.0)));
        if (MikuPanUniforms.uPadFlags.w == 0)
        {
            _744 = clamp(_726, vec3(0.0), vec3(1.0));
            break;
        }
        highp float _736 = isnan(0.00999999977648258209228515625) ? MikuPanUniforms.uHdrOutput.x : (isnan(MikuPanUniforms.uHdrOutput.x) ? 0.00999999977648258209228515625 : max(MikuPanUniforms.uHdrOutput.x, 0.00999999977648258209228515625));
        highp vec3 _741 = pow(_726, vec3(2.2000000476837158203125)) * _736;
        highp vec3 _742 = vec3(_736 * (isnan(1.0) ? MikuPanUniforms.uHdrOutput.y : (isnan(MikuPanUniforms.uHdrOutput.y) ? 1.0 : max(MikuPanUniforms.uHdrOutput.y, 1.0))));
        _744 = mix(mix(min(_741, _742), _742, isnan(_741)), _741, isnan(_742));
        break;
    } while(false);
    out_var_SV_Target0 = vec4(_744, _120.w);
}

