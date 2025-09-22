class DataEncryptorService {

  static String encryptCaesar(String text, int shift) {
    return String.fromCharCodes(text.codeUnits.map((codeUnit) {
      if (codeUnit >= 65 && codeUnit <= 90) { // Para letras maiúsculas (A-Z)
        return ((codeUnit - 65 + shift) % 26) + 65;
      } else if (codeUnit >= 97 && codeUnit <= 122) { // Para letras minúsculas (a-z)
        return ((codeUnit - 97 + shift) % 26) + 97;
      }
      return codeUnit; // Caracteres que não são letras permanecem os mesmos
    }));
  }

  static String decryptCaesar(String encryptedText, int shift) {
    return encryptCaesar(encryptedText, 26 - (shift % 26));
  }

}