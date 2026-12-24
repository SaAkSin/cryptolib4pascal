{ *********************************************************************************** }
{ *                              CryptoLib Library                                  * }
{ *                           Author - Ugochukwu Mmaduekwe                          * }
{ *                 Github Repository <https://github.com/Xor-el>                   * }
{ *                                                                                 * }
{ *  Distributed under the MIT software license, see the accompanying file LICENSE  * }
{ *          or visit http://www.opensource.org/licenses/mit-license.php.           * }
{ *                                                                                 * }
{ *                              Acknowledgements:                                  * }
{ *                                                                                 * }
{ *      Thanks to Sphere 10 Software (http://www.sphere10.com/) for sponsoring     * }
{ *                         the development of this library                         * }
{ * ******************************************************************************* * }

(* &&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&&& *)

unit ClpIHkdfBytesGenerator;

{$I ..\..\..\Include\CryptoLib.inc}

interface

uses
  ClpIDerivationFunction,
  ClpCryptoLibTypes;

type
  IHkdfBytesGenerator = interface(IDerivationFunction)
    ['{79B29B35-33BB-4056-9101-828C88D1ADB0}']

    /// <summary>
    /// Performs the extract (RFC 5869 sec. 2.2) step and returns the PRK bytes.
    /// A nil salt defaults to HashLen zero octets.
    /// </summary>
    function ExtractPRK(const ASalt, AIkm: TCryptoLibByteArray)
      : TCryptoLibByteArray;

  end;

implementation

end.
