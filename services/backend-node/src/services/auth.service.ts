import bcrypt from 'bcryptjs';
import jwt, { SignOptions } from 'jsonwebtoken';
import { db, getPrismaClient, memoryStore, UserRecord } from '../config/prisma';
import { env } from '../config/env';
import { buildJwtPayload, normalizeEmail } from '../domain/auth.rules';
import { LoginInput, RegisterInput } from '../schemas/auth.schema';
import { ConflictError, UnauthorizedError } from '../utils/errors';

export interface AuthResponseDTO {
  token: string;
  user: {
    id: string;
    email: string;
    name: string | null;
    createdAt: Date;
  };
}

export class AuthService {
  private static signSessionToken(user: { id: string; email: string }): string {
    const payload = buildJwtPayload(user);
    const options: SignOptions = {
      expiresIn: env.JWT_EXPIRES_IN as SignOptions['expiresIn']
    };
    return jwt.sign(payload, env.JWT_SECRET, options);
  }

  public static async register(input: RegisterInput): Promise<AuthResponseDTO> {
    const emailNormalized = normalizeEmail(input.email);

    let existingUser: UserRecord | null = null;
    if (db.isMemory) {
      existingUser =
        memoryStore.users.find((u) => u.email === emailNormalized) ?? null;
    } else {
      existingUser = await getPrismaClient().user.findUnique({
        where: { email: emailNormalized }
      });
    }

    if (existingUser) {
      throw new ConflictError('El correo electrónico ya se encuentra registrado');
    }

    const passwordHash = await bcrypt.hash(input.password, 10);
    const now = new Date();

    let createdUser: UserRecord;
    if (db.isMemory) {
      createdUser = {
        id: db.newId(),
        email: emailNormalized,
        name: input.name ? input.name.trim() : null,
        passwordHash,
        createdAt: now,
        updatedAt: now
      };
      memoryStore.users.push(createdUser);
    } else {
      createdUser = await getPrismaClient().user.create({
        data: {
          email: emailNormalized,
          name: input.name ? input.name.trim() : null,
          passwordHash
        }
      });
    }

    const token = this.signSessionToken(createdUser);
    return {
      token,
      user: {
        id: createdUser.id,
        email: createdUser.email,
        name: createdUser.name,
        createdAt: createdUser.createdAt
      }
    };
  }

  public static async login(input: LoginInput): Promise<AuthResponseDTO> {
    const emailNormalized = normalizeEmail(input.email);

    let user: UserRecord | null = null;
    if (db.isMemory) {
      user = memoryStore.users.find((u) => u.email === emailNormalized) ?? null;
    } else {
      user = await getPrismaClient().user.findUnique({
        where: { email: emailNormalized }
      });
    }

    if (!user) {
      throw new UnauthorizedError('Credenciales inválidas: correo o contraseña incorrectos');
    }

    const isPasswordValid = await bcrypt.compare(input.password, user.passwordHash);
    if (!isPasswordValid) {
      throw new UnauthorizedError('Credenciales inválidas: correo o contraseña incorrectos');
    }

    const token = this.signSessionToken(user);
    return {
      token,
      user: {
        id: user.id,
        email: user.email,
        name: user.name,
        createdAt: user.createdAt
      }
    };
  }
}
