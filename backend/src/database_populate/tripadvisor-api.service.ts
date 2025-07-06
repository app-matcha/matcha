import { Injectable } from '@nestjs/common';
import { HttpService } from '@nestjs/axios';
import { firstValueFrom } from 'rxjs';

@Injectable()
export class TripadvisorApiService {
  constructor(private readonly http: HttpService) {}

  async searchRestaurants(lat: number, lng: number, radiusKm = 1): Promise<any[]> {
    const url = `https://api.content.tripadvisor.com/api/v1/location/nearby_search`;
    const params = {
      latLong: `${lat},${lng}`,
      key: process.env.TRIPADVISOR_API_KEY,
      radius: radiusKm.toString(),
	  categoriy: 'restaurants',
      radiusUnit: 'km',
      language: 'en'
    };
    const headers = { 
      'accept': 'application/json'
    };
    
    const response = await firstValueFrom(this.http.get(url, { headers, params }));
    return response.data?.data || [];
  }

  async getRestaurantDetails(locationId: string): Promise<any> {
    const url = `https://api.content.tripadvisor.com/api/v1/location/${locationId}/details`;
    const params = {
      key: process.env.TRIPADVISOR_API_KEY,
      language: 'en',
      currency: 'EUR'
    };
    const headers = { 
      'accept': 'application/json'
    };
    
    const response = await firstValueFrom(this.http.get(url, { headers, params }));
    return response.data;
  }
}