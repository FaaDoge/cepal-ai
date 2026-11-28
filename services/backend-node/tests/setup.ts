import http from 'http';
import { Duplex } from 'stream';
import { Application } from 'express';
import { vi } from 'vitest';

class InMemorySocket extends Duplex {
  public remoteAddress = '127.0.0.1';
  public writable = true;
  public readable = true;

  _read(): void {}
  _write(
    _chunk: unknown,
    _encoding: BufferEncoding,
    callback: (error?: Error | null) => void
  ): void {
    callback();
  }
}

interface SupertestResponse {
  status: number;
  statusCode: number;
  body: any;
  text: string;
  headers: Record<string, any>;
}

class InProcessTestRequest implements PromiseLike<SupertestResponse> {
  private headers: Record<string, string> = {};
  private payload?: unknown;

  constructor(
    private readonly app: Application,
    private readonly method: string,
    private readonly url: string
  ) {}

  public set(field: string, value: string): this {
    this.headers[field.toLowerCase()] = value;
    return this;
  }

  public send(data?: unknown): this {
    this.payload = data;
    return this;
  }

  private async execute(): Promise<SupertestResponse> {
    return new Promise<SupertestResponse>((resolve, reject) => {
      const socket = new InMemorySocket();
      const req = new http.IncomingMessage(socket as any);
      req.method = this.method.toUpperCase();
      req.url = this.url;

      let bodyBuffer: Buffer | null = null;
      if (this.payload !== undefined) {
        const jsonString =
          typeof this.payload === 'string'
            ? this.payload
            : JSON.stringify(this.payload);
        bodyBuffer = Buffer.from(jsonString, 'utf-8');
        if (!this.headers['content-type']) {
          this.headers['content-type'] = 'application/json';
        }
        this.headers['content-length'] = String(bodyBuffer.byteLength);
      }

      req.headers = { ...this.headers };

      const res = new http.ServerResponse(req);
      res.assignSocket(socket as any);

      const chunks: Buffer[] = [];
      const origWrite = res.write.bind(res);
      const origEnd = res.end.bind(res);

      (res as any).write = (chunk: any, encoding?: any, cb?: any): boolean => {
        if (chunk) {
          chunks.push(
            Buffer.isBuffer(chunk) ? chunk : Buffer.from(String(chunk), encoding)
          );
        }
        return origWrite(chunk, encoding, cb);
      };

      (res as any).end = (chunk?: any, encoding?: any, cb?: any): http.ServerResponse => {
        if (chunk && typeof chunk !== 'function') {
          chunks.push(
            Buffer.isBuffer(chunk) ? chunk : Buffer.from(String(chunk), encoding)
          );
        }
        origEnd(chunk, encoding, cb);

        const rawText = Buffer.concat(chunks).toString('utf-8');
        let parsedBody: any = {};
        if (rawText.length > 0) {
          try {
            parsedBody = JSON.parse(rawText);
          } catch {
            parsedBody = rawText;
          }
        }

        const outHeaders: Record<string, any> = {};
        for (const [k, v] of Object.entries(res.getHeaders())) {
          outHeaders[k.toLowerCase()] = v;
        }

        resolve({
          status: res.statusCode,
          statusCode: res.statusCode,
          body: parsedBody,
          text: rawText,
          headers: outHeaders
        });
        return res;
      };

      try {
        this.app(req as any, res as any);
        if (bodyBuffer) {
          req.push(bodyBuffer);
        }
        req.push(null);
      } catch (err) {
        reject(err);
      }
    });
  }

  public then<TResult1 = SupertestResponse, TResult2 = never>(
    onfulfilled?:
      | ((value: SupertestResponse) => TResult1 | PromiseLike<TResult1>)
      | null,
    onrejected?: ((reason: any) => TResult2 | PromiseLike<TResult2>) | null
  ): Promise<TResult1 | TResult2> {
    return this.execute().then(onfulfilled, onrejected);
  }
}

vi.mock('supertest', () => {
  const createAgent = (app: Application) => ({
    get: (url: string) => new InProcessTestRequest(app, 'GET', url),
    post: (url: string) => new InProcessTestRequest(app, 'POST', url),
    put: (url: string) => new InProcessTestRequest(app, 'PUT', url),
    patch: (url: string) => new InProcessTestRequest(app, 'PATCH', url),
    delete: (url: string) => new InProcessTestRequest(app, 'DELETE', url)
  });
  return {
    default: createAgent,
    agent: createAgent
  };
});
