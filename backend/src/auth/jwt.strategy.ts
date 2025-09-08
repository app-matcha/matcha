import { Injectable, UnauthorizedException } from '@nestjs/common';
import { PassportStrategy } from '@nestjs/passport';
import { Strategy } from 'passport-custom';
import { Request } from 'express';
import { SupabaseService } from './supabase.service';

@Injectable()
export class JwtStrategy extends PassportStrategy(Strategy, 'jwt') {
	constructor(private readonly supabaseService: SupabaseService) {
		super();
	}

	async validate(req: Request): Promise<any> {
		try {
			// Extract token from Authorization header
			const authHeader = req.headers.authorization;
			if (!authHeader || !authHeader.startsWith('Bearer ')) {
				throw new UnauthorizedException('No token provided');
			}

			const token = authHeader.substring(7); // Remove 'Bearer ' prefix

			// Verify the token with Supabase
			const user = await this.supabaseService.verifyToken(token);
			
			return {
				userId: user.id,
				email: user.email,
				role: user.role || 'user', // Default role if not specified
				supabaseUser: user,
			};
		} catch (error) {
			throw new UnauthorizedException('Invalid token');
		}
	}
}
