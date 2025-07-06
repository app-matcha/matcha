import { Injectable, Logger } from '@nestjs/common';
import { TripadvisorApiService } from './tripadvisor-api.service';
import { generateGrid } from './utils/geo-grid';
import { PrismaService } from '../database/prisma.service'; // Adjust the import path as needed

@Injectable()
export class DatasetPopulateService {
  private readonly logger = new Logger(DatasetPopulateService.name);
  private readonly prisma: PrismaService;

  constructor(private readonly tripadvisorApi: TripadvisorApiService, prismaService: PrismaService) {
    this.prisma = prismaService;
  }


  async populate(minLat: number, maxLat: number, minLng: number, maxLng: number, radiusKm = 1) {
    const points = generateGrid(minLat, maxLat, minLng, maxLng, 0.01); // ~1km grid

    for (const [lat, lng] of points) {
      try {
        const basicRestaurants = await this.tripadvisorApi.searchRestaurants(lat, lng, radiusKm);

        for (const basic of basicRestaurants) {
          const exists = await this.restaurantExists(basic.location_id);
          if (exists) continue;

          const detailed = await this.tripadvisorApi.getRestaurantDetails(basic.location_id);
          const normalized = this.normalizeRestaurant(detailed);

          await this.saveRestaurant(normalized);
        }
      } catch (err) {
        this.logger.warn(`Error at lat:${lat}, lng:${lng}: ${err.message}`);
      }
    }
  }

async restaurantExists(locationId: string): Promise<boolean> {
	// Example with Prisma:
	const restaurant = await this.prisma.restaurant.findUnique({
	  where: { locationId: locationId }
	});
	return !!restaurant;

}

  normalizeRestaurant(data: any) {
    return {
      locationId: data.location_id,
      name: data.name || 'Unknown Restaurant',
      description: data.description || null,
      address: data.address_obj?.address_string || 'Unknown Address',
      street1: data.address_obj?.street1 || null,
      street2: data.address_obj?.street2 || null,
      city: data.address_obj?.city || 'Unknown City',
      postalCode: data.address_obj?.postalcode || null,
      country: data.address_obj?.country || 'Unknown Country',
      latitude: data.latitude ? parseFloat(data.latitude) : 0,
      longitude: data.longitude ? parseFloat(data.longitude) : 0,
      email: data.email || null,
      phone: data.phone || null,
      website: data.website || null,
      tripUrl: data.web_url || null,
      priceLevel: data.price_level || null,
      rating: data.rating ? parseFloat(data.rating) : null,
      numReviews: data.num_reviews ? parseInt(data.num_reviews) : null,
      ranking: data.ranking ? parseInt(data.ranking) : null,
      rankingString: data.ranking_string || null,
      photoCount: data.photo_count ? parseInt(data.photo_count) : null,
    };
  }

  async saveRestaurant(data: any) {
    try {
      await this.prisma.restaurant.create({
        data: {
          locationId: data.locationId,
          name: data.name,
          description: data.description,
          address: data.address,
          street1: data.street1,
          street2: data.street2,
          city: data.city,
          postalCode: data.postalCode,
          country: data.country,
          latitude: data.latitude,
          longitude: data.longitude,
          email: data.email,
          phone: data.phone,
          website: data.website,
          tripUrl: data.tripUrl,
          priceLevel: data.priceLevel,
          rating: data.rating,
          numReviews: data.numReviews,
          ranking: data.ranking,
          rankingString: data.rankingString,
          photoCount: data.photoCount,
        }
      });
      this.logger.log(`Saved restaurant: ${data.name}`);
    } catch (error) {
      this.logger.error(`Error saving restaurant ${data.name}: ${error.message}`);
    }
  }
}