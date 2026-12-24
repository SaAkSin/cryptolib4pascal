{ Encrypts and signs Korean text in the ways a program does. The cryptography module of Python
  gave the expected values. The parameters are put in variables of interfaces first, because an
  object made in the call itself would be freed too early. }
program CryptoLibTests;

{$APPTYPE CONSOLE}

uses
  {$IFDEF UNIX}cwstring,{$ENDIF} SysUtils, ClpIBufferedCipher, ClpCipherUtilities,
  ClpICipherParameters, ClpParameterUtilities, ClpParametersWithIV, ClpAeadParameters,
  ClpIKeyParameter, ClpKeyParameter, ClpConverters, ClpEncoders, ClpSecureRandom,
  ClpISecureRandom, ClpECUtilities, ClpIX9ECAsn1Objects, ClpECParameters, ClpIECParameters,
  ClpSignerUtilities, ClpISigner, ClpGeneratorUtilities, ClpECGenerators,
  ClpIAsymmetricCipherKeyPair, ClpIAsymmetricCipherKeyPairGenerator, ClpKeyGenerationParameters,
  ClpIKeyGenerationParameters, ClpEd25519Parameters, ClpIEd25519Parameters;

const
  Text = '아띠 스튜디오';

var
  Failures: Integer = 0;

procedure Check(const Name: string; Good: Boolean);
begin
  if Good then
    WriteLn('ok   ', Name)
  else
  begin
    WriteLn('FAIL ', Name);
    Inc(Failures);
  end;
end;

function Utf8(const S: string): TBytes;
begin
  Result := TConverters.ConvertStringToBytes(S, TEncoding.UTF8);
end;

{ The bytes 0, 1, 2 and so on }
function Counting(Count: Integer): TBytes;
var
  I: Integer;
begin
  SetLength(Result, Count);
  for I := 0 to Count - 1 do
    Result[I] := I;
end;

procedure CheckBytes(const Name: string; const Bytes: TBytes; const Expected: string);
begin
  Check(Name, SameText(THexEncoder.Encode(Bytes, False), Expected));
end;

procedure TestCipher(const Algorithm: string; const Params: ICipherParameters;
  const Expected: string);
var
  Cipher: IBufferedCipher;
  Secret: TBytes;
begin
  Cipher := TCipherUtilities.GetCipher(Algorithm);
  Cipher.Init(True, Params);
  Secret := Cipher.DoFinal(Utf8(Text));
  CheckBytes(Algorithm, Secret, Expected);
  Cipher.Init(False, Params);
  Check(Algorithm + ' and back',
    TConverters.ConvertBytesToString(Cipher.DoFinal(Secret), TEncoding.UTF8) = Text);
end;

procedure TestCiphers;
var
  Key: IKeyParameter;
  Params: ICipherParameters;
  Cipher: IBufferedCipher;
  Secret: TBytes;
  Refused: Boolean;
begin
  Key := TParameterUtilities.CreateKeyParameter('AES', Counting(32));
  Params := TParametersWithIV.Create(Key, Counting(16));
  TestCipher('AES/CBC/PKCS7PADDING', Params,
    'a89a7e24976b0f00df29bcb23ab4229d8caf6caa7993d46e3de356b7638dee13');
  Params := TAeadParameters.Create(Key, 128, Counting(12), Utf8('head'));
  TestCipher('AES/GCM/NOPADDING', Params,
    'ab9752f05845e2f707e57a012d02ecf96f4e2322e0950815c1b5221389a9c8d7562db3');
  Params := TAeadParameters.Create(TKeyParameter.Create(Counting(32)) as IKeyParameter, 128,
    Counting(12), Utf8('head'));
  TestCipher('CHACHA20-POLY1305', Params,
    '656e8cebb4b785ac3d27d27904f69af725e8163c165f6bc0090095e063291f7c1cc856');
  Params := TAeadParameters.Create(Key, 128, Counting(12), Utf8('head'));
  Cipher := TCipherUtilities.GetCipher('AES/GCM/NOPADDING');
  Cipher.Init(True, Params);
  Secret := Cipher.DoFinal(Utf8(Text));
  Secret[3] := Secret[3] xor 1;
  Cipher.Init(False, Params);
  Refused := False;
  try
    Cipher.DoFinal(Secret);
  except
    Refused := True;
  end;
  Check('AES-GCM refuses changed bytes', Refused);
end;

procedure TestSignature(const Algorithm: string; const Keys: IAsymmetricCipherKeyPair);
var
  Signer: ISigner;
  Message, Signature: TBytes;
begin
  Message := Utf8(Text);
  Signer := TSignerUtilities.GetSigner(Algorithm);
  Signer.Init(True, Keys.Private);
  Signer.BlockUpdate(Message, 0, Length(Message));
  Signature := Signer.GenerateSignature();
  Signer.Init(False, Keys.Public);
  Signer.BlockUpdate(Message, 0, Length(Message));
  Check(Algorithm, Signer.VerifySignature(Signature));
  Message[0] := Message[0] xor 1;
  Signer.Init(False, Keys.Public);
  Signer.BlockUpdate(Message, 0, Length(Message));
  Check(Algorithm + ' refuses changed text', not Signer.VerifySignature(Signature));
end;

procedure TestKeys;
var
  Random: ISecureRandom;
  Curve: IX9ECParameters;
  Domain: IECDomainParameters;
  Generator: IAsymmetricCipherKeyPairGenerator;
  Keys: IAsymmetricCipherKeyPair;
  Settings: IKeyGenerationParameters;
  Cipher: IBufferedCipher;
  Secret, Message: TBytes;
  Ed: IEd25519PrivateKeyParameters;
  Signer: ISigner;
begin
  Random := TSecureRandom.Create();
  Generator := TGeneratorUtilities.GetKeyPairGenerator('RSA');
  Settings := TKeyGenerationParameters.Create(Random, 2048);
  Generator.Init(Settings);
  Keys := Generator.GenerateKeyPair();
  TestSignature('SHA-256withRSA', Keys);
  Cipher := TCipherUtilities.GetCipher('RSA/NONE/OAEPWITHSHA-256ANDMGF1PADDING');
  Cipher.Init(True, Keys.Public);
  Secret := Cipher.DoFinal(Utf8(Text));
  Cipher.Init(False, Keys.Private);
  Check('RSA encryption',
    TConverters.ConvertBytesToString(Cipher.DoFinal(Secret), TEncoding.UTF8) = Text);

  Curve := TECUtilities.FindECCurveByName('P-256');
  Domain := TECDomainParameters.Create(Curve.Curve, Curve.G, Curve.N, Curve.H, Curve.GetSeed);
  Generator := TGeneratorUtilities.GetKeyPairGenerator('ECDSA');
  Settings := TECKeyGenerationParameters.Create(Domain, Random);
  Generator.Init(Settings);
  TestSignature('SHA-256withECDSA', Generator.GenerateKeyPair());

  Ed := TEd25519PrivateKeyParameters.Create(Counting(32));
  CheckBytes('Ed25519 public key', Ed.GeneratePublicKey().GetEncoded(),
    '03a107bff3ce10be1d70dd18e74bc09967e4d6309ba50d5f1ddc8664125531b8');
  Signer := TSignerUtilities.GetSigner('Ed25519');
  Signer.Init(True, Ed);
  Message := Utf8(Text);
  Signer.BlockUpdate(Message, 0, Length(Message));
  CheckBytes('Ed25519 signature', Signer.GenerateSignature(),
    '27bf4dd6f794c576ce5039b696755a4b077ab4112ee3d5d55da5030627e6fc12' +
    'c988fa4fb14155315b774653decbbbe5469f23ed9e082ada3f562b2615b6df0a');
end;

begin
  TestCiphers;
  TestKeys;
  if Failures > 0 then
  begin
    WriteLn(Failures, ' tests failed.');
    Halt(1);
  end;
  WriteLn('All tests passed.');
end.
