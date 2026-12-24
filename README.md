# CryptoLib4Pascal
> 아띠 스튜디오 패키지로 만든 CryptoLib4Pascal

암호화와 전자 서명, 인증서를 다루는 유닛 모음입니다. AES, ChaCha20-Poly1305, RSA, ECDSA, Ed25519, X25519, 양자 내성 암호(ML-KEM, ML-DSA, SLH-DSA), X.509 인증서, PEM 등이 있습니다. OpenSSL 같은 라이브러리를 따로 설치하지 않아도 되고, 화면이 없는 프로그램과 리눅스 서버에서도 쓸 수 있습니다.

소스는 [CryptoLib4Pascal](https://github.com/Xor-el/CryptoLib4Pascal) 3.6에서 가져왔고, 유닛은 고치지 않았습니다. CryptoLib4Pascal 프로젝트가 만든 공식 패키지는 아닙니다.

## 설치

아띠 스튜디오에서 프로젝트를 열고 **Project > Add Package...**에 `saaksin/cryptolib4pascal`을 적습니다. 터미널에서는 이렇게 합니다.

```sh
arti add saaksin/cryptolib4pascal
```

이 패키지가 쓰는 [hashlib4pascal](https://github.com/SaAkSin/hashlib4pascal)과 [simplebaselib4pascal](https://github.com/SaAkSin/simplebaselib4pascal)도 함께 설치됩니다. 유닛이 900개가 넘어서 처음 컴파일할 때는 1분쯤 걸릴 수 있습니다.

## 사용 예

AES-256-GCM으로 글을 암호화하고 다시 풉니다. 암호문이 한 바이트라도 바뀌면 풀 때 예외가 납니다.

```pascal
uses
  {$IFDEF UNIX}cwstring,{$ENDIF} SysUtils, ClpIBufferedCipher, ClpCipherUtilities,
  ClpICipherParameters, ClpParameterUtilities, ClpAeadParameters, ClpISecureRandom,
  ClpSecureRandom;

var
  Random: ISecureRandom;
  Params: ICipherParameters;
  Cipher: IBufferedCipher;
  Key, Nonce, Secret: TBytes;
begin
  Random := TSecureRandom.Create;
  SetLength(Key, 32);
  SetLength(Nonce, 12); // 같은 열쇠로 암호화할 때마다 새로 만들어야 합니다.
  Random.NextBytes(Key);
  Random.NextBytes(Nonce);
  Params := TAeadParameters.Create(TParameterUtilities.CreateKeyParameter('AES', Key), 128,
    Nonce, nil);

  Cipher := TCipherUtilities.GetCipher('AES/GCM/NOPADDING');
  Cipher.Init(True, Params);
  Secret := Cipher.DoFinal(TEncoding.UTF8.GetBytes(UnicodeString('비밀 문서')));

  Cipher.Init(False, Params);
  WriteLn(UTF8Encode(TEncoding.UTF8.GetString(Cipher.DoFinal(Secret))));
end.
```

`TAeadParameters.Create`처럼 만든 객체는 위의 `Params`처럼 인터페이스 변수에 먼저 넣고 넘기세요. 호출하는 자리에서 바로 만들어 넘기면 Free Pascal이 객체를 너무 일찍 없앨 수 있습니다.

RSA, ECDSA, Ed25519의 예는 [tests/CryptoLibTests.dpr](tests/CryptoLibTests.dpr)에, 인증서와 양자 내성 암호의 예는 [원본의 예제](https://github.com/Xor-el/CryptoLib4Pascal/tree/master/CryptoLib.Examples/src/Examples)에 있습니다.

## 원본과 다른 점

`CryptoLib/src`의 유닛을 `src`에 그대로 넣었습니다. Delphi와 Lazarus의 프로젝트 파일(`Packages`), 원본의 시험, 예제, 성능 측정 프로그램은 넣지 않았습니다.

## 버전

버전의 앞 두 자리는 CryptoLib4Pascal의 버전과 같습니다. `3.6.0`에는 3.6의 소스가 들어 있습니다. 이 패키지에서만 고친 것이 있으면 마지막 자리를 올립니다.

새 버전을 가져올 때는 이렇게 합니다. HashLib4Pascal과 SimpleBaseLib4Pascal의 새 버전이 필요한지도 확인하고, 필요하면 두 패키지를 먼저 올린 다음 `arti.json`의 `dependencies`를 고칩니다.

```sh
scripts/update.sh 3.6
git diff
tests/run.sh
tests/upstream.sh 3.6
```

## 시험

Free Pascal 3.2.4가 필요하고, 두 패키지 `hashlib4pascal`과 `simplebaselib4pascal`의 저장소가 이 저장소 옆에 있어야 합니다. 다른 곳에 있으면 `HASHLIB`과 `SIMPLEBASELIB`에 폴더를 적습니다. 모든 유닛을 아띠 스튜디오와 같은 옵션으로 컴파일하고, 한글을 암호화하고 서명한 결과를 Python으로 계산한 값과 비교합니다.

```sh
tests/run.sh
```

`tests/upstream.sh 3.6`은 CryptoLib4Pascal의 시험 1,647개를 내려받아 이 패키지의 유닛으로 실행합니다. 몇 분 걸립니다.

## 라이선스

원본과 같은 [MIT](LICENSE)입니다. 프로그램을 배포할 때 이 라이선스 글을 함께 넣어야 합니다. 저작권은 Ugochukwu Mmaduekwe에게 있습니다. 이 저장소에서 더한 스크립트와 시험도 같은 라이선스입니다.
