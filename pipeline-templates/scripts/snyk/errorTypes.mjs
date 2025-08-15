#!/usr/bin/env zx

export class YamlValidationError extends Error {
  constructor(field, errorType, details) {
    super(`YAML Validation Error: ${field} - ${errorType}`);
    this.name = 'YamlValidationError';
    this.field = field;
    this.errorType = errorType;
    this.details = details;
  }

  toString() {
    return `${this.name}: ${this.field} - ${this.errorType}${
      this.details ? ` (${this.details})` : ''
    }`;
  }
}
