import { PassportStrategy } from '@nestjs/passport';
import { ExtractJwt, Strategy } from 'passport-jwt';
import { Injectable } from '@nestjs/common';

@Injectable()
export class JwtStrategy extends PassportStrategy(Strategy) {
	constructor() {
		if (!process.env.JWT_SECRET) {
			throw new Error('JWT_SECRET environment variable is not defined. Please set it before starting the application.');
		}
		super({
			jwtFromRequest: ExtractJwt.fromAuthHeaderAsBearerToken(),
			secretOrKey: process.env.JWT_SECRET,
			ignoreExpiration: false,
		});
	}

	async validate(payload: any) {
		return {
			userId: payload.sub,
			email: payload.email,
			role: payload.role,
		};
	}
}
