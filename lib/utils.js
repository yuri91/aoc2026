export class NotImplemented extends Error {
  constructor(message = 'not implemented') {
    super(message);
    this.name = 'NotImplemented';
  }
}

export function parseIntList(input) {
  return input.split("\n").map(i => parseInt(i));
}
export function parseCharList(input) {
  return [...input];
}
