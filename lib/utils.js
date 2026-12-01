export class NotImplemented extends Error {
  constructor(message = 'not implemented') {
    super(message);
    this.name = 'NotImplemented';
  }
}
