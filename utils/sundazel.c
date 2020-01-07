// $Id: sundazel.c,v 0.4 2020/01/07 03:16:01 mcalabre Exp $

#include <math.h>
#include <time.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>


int sundazel(char *mode, double coord, double longitude, double latitude,
  int year, int month, int day,
  double *ra, double *dec, double *eot, double *utc, double *ha, double *az,
  double *el, double *blng, double *blat, double *olng, double *olat);

int refract(double el, double *corr);

const double LNG = +151.18130;
const double LAT =  -33.85865;
const double TZ  =  +10.0;

char usage[] =
"Usage: sundazel [option] [yyyymmdd]\n"
"\n"
"sundazel computes the time (AEST, without DST correction) of the Sun's\n"
"passage through the specified azimuth, apparent elevation, boreal\n"
"longitude, boreal latitude, occidental longitude, or occidental latitude,\n"
"rising or setting where relevant, for 7 Sorrie St, Balmain on the specified\n"
"date (default today).\n"
"The apparent hour angle, azimuth, elevation, boreal longitude and\n"
"latitude, occidental longitude and latitude are also printed, in degrees.\n"
"\n"
"Options:\n"
"  -m   The Solar passage required and, if relevant, the coordinate value\n"
"       in degrees:\n"
"         sunrise           Sunrise.\n"
"         sunset            Sunset.\n"
"         az=<az>           Solar azimuth.\n"
"         el_rise=<el>      Apparent Solar elevation, rising.\n"
"         el_set=<el>       Apparent Solar elevation, setting.\n"
"         blng=<blng>       Apparent Solar boreal longitude.\n"
"         blat_rise=<blat>  Apparent Solar boreal latitude, rising.\n"
"         blat_set=<blat>   Apparent Solar boreal latitude, setting.\n"
"         olng_rise=<olng>  Apparent Solar occidental longitude, rising.\n"
"         olng_set=<olng>   Apparent Solar occidental longitude, setting.\n"
"         olat=<olat>       Apparent Solar occidental latitude.\n"
"  -v   Also print the Sun's right ascension, declination (deg), and the\n"
"       Equation of Time (min).\n"
"\n"
"Boreal longitude and latitude form a right-handed spherical coordinate\n"
"system with its pole at the north-point on the horizon and origin of\n"
"longitude at the zenith.  Occidental longitude and latitude are similar\n"
"except with the pole at the west-point.\n"
"\n"
"Sunrise and sunset correspond to first/last contact of the Sun's limb on\n"
"the horizon, corresponding to apparent elevation -0.267 deg.  If no\n"
"options are specified, the default is to calculate the time of sunset\n"
"If more than one m option is specified, only the last is effective.\n";


int main(int argc, char **argv)

{
  char   *ident, mode[16];
  int    date = 0, i, iy, im, id, verbose = 0;
  double coord = 0.0;
  time_t tloc;
  struct tm tmval;

  strcpy(mode, "sunset");

  // Parse options.
  for (i = 1; i < argc && argv[i][0] == '-'; i++) {
    switch (argv[i][1]) {
    case 'm':
      if (++i < argc) {
        int j;
        for (j = 0; j < 16; j++) {
          if (argv[i][j] == '=' || argv[i][j] == '\0') break;
        }

        if (j == 16) goto usage;

        strncpy(mode, argv[i], j);
        mode[j] = '\0';

        if (strcmp(mode, "sunrise") == 0 ||
            strcmp(mode, "sunset")  == 0) {
          // No coordinate value.
          ident = "elevation";
          break;
        }

        if (strcmp(mode, "az") == 0) {
          ident = "azimuth";
        } else if (strcmp(mode, "el_rise") == 0 ||
                   strcmp(mode, "el_set")  == 0) {
          ident = "elevation";
        } else if (strcmp(mode, "blng") == 0) {
          ident = "boreal longitude";
        } else if (strcmp(mode, "blat_rise") == 0 ||
                   strcmp(mode, "blat_set")  == 0) {
          ident = "boreal latitude";
        } else if (strcmp(mode, "olng_rise") == 0 ||
                   strcmp(mode, "olng_set")  == 0) {
          ident = "occidental longitude";
        } else if (strcmp(mode, "olat") == 0) {
          ident = "occidental latitude";
        } else {
          goto usage;
        }

        // Set the coordinate value.
        if (argv[i][j] == '=') {
          j++;
          coord = atof(argv[i]+j);
        } else {
          goto usage;
        }

      } else {
        goto usage;
      }

      break;

    case 'v':
      verbose = 1;
      break;

    default:
      goto usage;
    }
  }

  if (i < argc) {
    date = atoi(argv[i]);

    if (++i < argc) goto usage;
  }

  // Get the year, month, and day.
  if (date) {
    iy = date/10000;
    im = (date/100)%100;
    id = date%100;
  } else {
    // No date given, use today's date.
    time(&tloc);
    localtime_r(&tloc, &tmval);
    iy = tmval.tm_year + 1900;
    im = tmval.tm_mon + 1;
    id = tmval.tm_mday;
  }

  double ra, dec, eot, utc, ha, az, el, blng, blat, olng, olat;
  if (sundazel(mode, coord, LNG, LAT, iy, im, id, &ra, &dec, &eot, &utc,
               &ha, &az, &el, &blng, &blat, &olng, &olat)) {
    printf("The Sun does not attain the requested %s on %d-%02d-%02d.\n",
           ident, iy, im, id);

  } else {
    double aest = fmod(utc + TZ + 0.5/60.0, 24.0);
    printf("  %02d:%02d%8.2f%8.2f%8.2f%8.2f%8.2f%8.2f%8.2f", (int)aest,
      (int)(60*fmod(aest,1.0)), ha, az, el, blng, blat, olng, olat);
    if (verbose) {
      printf("%8.2f%8.2f%8.2f", ra, dec, eot);
    }
    printf("\n");
  }

  return 0;

usage:
  fprintf(stderr, "%s", usage);
  return 1;
}

//============================================================================
// sundazel() - Compute UTC of Solar passage
// -----------------------------------------
// sundazel() computes the UTC for the given Solar azimuth, elevation, boreal
// longitude, boreal latitude, // occidental longitude, or occidental
// latitude.
//
// Corresponding to the computed UTC, also returned are the Solar right
// ascension, declination, the Equation of Time, the apparent Solar hour
// angle, azimuth, elevation, boreal longitude and latitude, occidental
// longitude and latitude.
//
// Given:
//   mode      *char     String indicating the Solar passage for which UTC is
//                       to be computed:
//                           sunrise: Sunrise,
//                            sunset: Sunset.
//                                az: Azimuth,
//                           el_rise: Apparent elevation (rising),
//                            el_set: Apparent elevation (setting),
//                              blng: Apparent boreal longitude,
//                         blat_rise: Apparent boreal latitude (rising),
//                          blat_set: Apparent boreal latitude (setting),
//                         olng_rise: Apparent occidental longitude (rising),
//                          olng_set: Apparent occidental longitude (setting),
//                              olat: Apparent occidental latitude.
//   coord     double    The coordinate value corresponding to mode (deg).
//   longitude double    The observer's longitude (deg).
//   latitude  double    The observer's latitude (deg).
//   year      int       Year.
//   month     int       Month.
//   day       int       Day of month.
//
// Returned:
//   ra        double*   Solar right ascension (deg).
//   dec       double*   Solar declination (deg).
//   eot       double*   Equation of Time (min).
//   utc       double*   UTC (hr).
//   ha        double*   Apparent Solar hour angle (deg).
//   az        double*   Solar azimuth (deg).
//   el        double*   Apparent Solar elevation (deg).
//   blng      double*   Apparent Solar boreal longitude (deg).
//   blat      double*   Apparent Solar boreal latitude (deg).
//   olng      double*   Apparent Solar occidental longitude (deg).
//   olat      double*   Apparent Solar occidental latitude (deg).
//
// Function return value:
//             int       Status return value:
//                         0: Success.
//                         1: The Sun does not attain the requested azimuth,
//                            apparent elevation, boreal longitude, boreal
//                            latitude, occidental longitude, or occidental
//                            latitude on the date specified.
//
// Notes:
//   1: Null pointers may be provided for any of the returned values that are
//      not required.
//
//   2: Atmospheric refraction is accounted for using a simple model.
//      Specify apparent elevation = 0 for the centre of the Sun observed to
//      be on the horizon.
//
//   3: Sunrise/set is taken as the time of first/last contact of the Sun's
//      limb with the horizon, whereas its apparent elevation refers to the
//      centre of its disk.  Thus its 16 arcmin mean radius must be taken into
//      account.  Set apparent elevation to -0°.2667 for sunrise/set on the
//      horizon for an observer at sea level.
//
//   4. An adjustment to the rise/set elevation may be needed to account for
//      the observer's altitude.
//
//   5: Twilight is defined to start and end when the Sun's elevation is
//         -6 deg: Civil twilight,
//        -12 deg: Nautical twilight,
//        -18 deg: Astronomical twilight.
//
//   6: Euler angles for transformations between systems:
//        (-ha,dec) -> (-az,el):
//           Phi_0 = 90, Theta = 90 - latitude, Phi = -90.
//
//        (-ha,dec) -> (blng,blat):
//           Phi_0 = 90, Theta = -latitude, Phi = 90.
//
//        (-ha,dec) -> (olng,olat):
//           Phi_0 = 0, Theta = 90, Phi = -latitude.
//
//        (-az,el) -> (blng,blat):
//           Phi_0 = 90, Theta = 90, Phi = -90.
//
//        (-az,el) -> (olng,olat):
//           Phi_0 = 0, Theta = -90, Phi = 90.
//
//   7: Formulae from aa.usno.navy.mil/faq/docs/SunApprox.php
//                    aa.usno.navy.mil/faq/docs/GAST.php
//
//   8: Validated against ssd.jpl.nasa.gov/horizons.cgi
//                    and www.esrl.noaa.gov/gmd/grad/solcalc
//
//============================================================================

int sundazel(
  char   *mode,
  double coord,
  double longitude,
  double latitude,
  int    year,
  int    month,
  int    day,
  double *ra_,
  double *dec_,
  double *eot_,
  double *utc_,
  double *ha_,
  double *az_,
  double *el_,
  double *blng_,
  double *blat_,
  double *olng_,
  double *olat_)

{
  const double PI  = 3.141592653589793238462643;
  const double D2R = PI / 180.0;
  const double R2D = 180.0 / PI;
  const double TOL = 0.0001;

  if (ra_   == 0x0 &&
      dec_  == 0x0 &&
      eot_  == 0x0 &&
      utc_  == 0x0 &&
      ha_   == 0x0 &&
      az_   == 0x0 &&
      el_   == 0x0 &&
      blng_ == 0x0 &&
      blat_ == 0x0 &&
      olng_ == 0x0 &&
      olat_ == 0x0) {
    // Nothing to do!
    return 0;
  }

  // Compute the Julian Date at 0h UTC on the specified UTC date.
  // Adapted from SoFA routine iauCal2jd().
  int jm, jy;
  if (month < 1) {
    jy = year - 1 + month/12;
    jm = 12 + month%12;
  } else {
    jy = year + (month-1)/12;
    jm = (month-1)%12 + 1;
  }

  long km = (jm - 14)/12;
  double jd0 = (double)((1461L*(4800L + jy + km))/4L
                      + (367L*(jm - 2 - 12*km))/12L
                      - (3L*((4900L + jy + km)/100L))/4L
                      + day - 32075L) - 0.5;

  // Number of days since epoch J2000.0.
  double D0 = jd0 - 2451545.0;

  double coslat = cos(latitude*D2R);
  double sinlat = sin(latitude*D2R);

  // Convert observer's longitude to hour.
  double lnghr = longitude / 15.0;

  // Set first approximation of UTC rise/set time to local noon (hr).
  double utc =  12.0 - lnghr;

  double L, alpha, delta, cosdec, sindec, ha;
  for (int i = 0; i < 2; i++) {
    double D = D0 + utc/24.0;

    // Mean longitude of the Sun, corrected for aberration (deg).
    L = fmod(280.459 + 0.98564736*D, 360.0);
    if (L < 0.0) L += 360.0;

    // Mean anomaly of the Sun (deg).
    double g = fmod(357.529 + 0.98560028*D, 360.0);

    // Ecliptic longitude and latitude of the Sun (deg), accurate to 1 arcmin.
    g *= D2R;
    double lambda = fmod(L + 1.915*sin(g) + 0.020*sin(2.0*g), 360.0);
    if (lambda < 0.0) lambda += 360.0;

    // Obliquity of the ecliptic (deg).
    double epsilon = 23.439 - 0.00000036*D;

    // Sun-Earth distance (AU).
    double R = 1.00014 - 0.01671*cos(g) - 0.00014*cos(2.0*g);

    // Solar radius (deg).
    double SD = 0.2666 / R;

    // True Solar right ascension and declination (rad).
    lambda  *= D2R;
    epsilon *= D2R;
    alpha = atan2(cos(epsilon)*sin(lambda), cos(lambda));
    delta = asin(sin(epsilon)*sin(lambda));

    cosdec = cos(delta);
    sindec = sin(delta);

    // Convert to degrees and normalise the RA.
    alpha *= R2D;
    delta *= R2D;
    if (alpha < 0.0) alpha += 360.0;

    // Compute true hour angle at the specified azimuth or elevation (deg).
    if (strcmp(mode, "az") == 0) {
      // Sun at the specified azimuth (unaffected by refraction).
      double az = fmod(coord, 360.0);
      if (az < 0.0) az += 360.0;

      if (az == 0.0 || az == 180.0) {
        ha = 0.0;

      } else {
        double cosaz = cos(az*D2R);
        double sinaz = sin(az*D2R);
        double x = sinlat*cosdec*sinaz;
        double y =       -cosdec*cosaz;
        double z = coslat*sindec*sinaz;
        double r = sqrt(x*x + y*y);
        if (r < fabs(z)) {
          // No solution.
          return 1;
        }

        double u = atan2(y, x);
        double v = acos(z/r);

        // Select the appropriate root.
        for (int j = -1; j <= 1; j += 2) {
          ha = u + j*v;
          double cosha = cos(ha);
          double sinha = sin(ha);
          double azj = 90.0 - atan2(-sinlat*cosdec*cosha + coslat*sindec,
                                           -cosdec*sinha)*R2D;
          azj = fmod(azj, 360.0);
          if (azj < 0.0) azj += 360.0;
          if (fabs(azj-az) < TOL) break;
        }
      }

      ha *= R2D;

    } else if (strcmp(mode, "sunrise") == 0 ||
               strcmp(mode, "sunset")  == 0 ||
               strcmp(mode, "el_rise") == 0 ||
               strcmp(mode, "el_set")  == 0) {
      // Sun at the specified apparent elevation, rising or setting.
      double el;
      if (mode[0] == 's') {
        // Sunrise/set.
        el = -SD;
      } else {
        el = coord;
      }

      // Correct for refraction.
      double corr;
      refract(el, &corr);
      el -= corr;

      double sinel = sin(el*D2R);
      double cosha = (sinel - sindec*sinlat) / (cosdec*coslat);

      // Does the Sun attain the specified apparent elevation?
      if (1.0 < fabs(cosha)) {
        // No solution.
        return 1;
      }

      if (mode[3] == 'r') {
        // Sun rising above the specified apparent elevation.
        ha = -acos(cosha);
      } else {
        // Sun setting below the specified apparent elevation.
        ha =  acos(cosha);
      }

      ha *= R2D;

    } else if (strncmp(mode, "blng", 4) == 0) {
      // Sun at the specified apparent boreal longitude.
      double blng = fmod(coord, 360.0);
      if (blng < 0.0) {
        blng += 360.0;
      }

      double cosblng = cos(blng*D2R);
      double sinblng = sin(blng*D2R);
      double x =  coslat*cosdec*sinblng;
      double y =         cosdec*cosblng;
      double z = -sinlat*sindec*sinblng;
      double r = sqrt(x*x + y*y);
      if (r < fabs(z)) {
        // No solution.
        return 1;
      }

      double u = atan2(y, x);
      double v = acos(z/r);

      // Select the appropriate root.
      for (int j = -1; j <= 1; j += 2) {
        ha = u + j*v;
        double cosha = cos(ha);
        double sinha = sin(ha);
        double blngj = 90.0 + atan2(-coslat*cosdec*cosha - sinlat*sindec,
                                           -cosdec*sinha)*R2D;

        blngj = fmod(blngj, 360.0);
        if (blngj < 0.0) blngj += 360.0;
        if (fabs(blngj-blng) < TOL) break;
      }

      ha *= R2D;

    } else if (strncmp(mode, "blat", 4) == 0) {
      // Sun at the specified apparent boreal latitude, rising or setting.
      double blat = coord;

      double x = sinlat*cosdec;
      double y = 0.0;
      double z = coslat*sindec - sin(blat*D2R);
      double r = sqrt(x*x + y*y);
      if (x == 0.0 || r < fabs(z)) {
        // No solution.
        return 1;
      }

      double u = atan2(y, x);
      double v = acos(z/r);

      // Select the appropriate root.
      for (int j = -1; j <= 1; j += 2) {
        ha = (u + j*v)*R2D;

        if (ha < -180.0) {
          ha += 360.0;
        } else if (180.0 < ha) {
          ha -= 360.0;
        }

        if (mode[5] == 'r') {
          // Sun rising above the specified boreal latitude.
          if (ha <= 0.0) break;
        } else {
          // Sun setting below the specified boreal latitude.
          if (0.0 <= ha) break;
        }
      }

    } else if (strncmp(mode, "olng", 4) == 0) {
      // Sun at the specified apparent occidental longitude, rising or setting.
      double olng = fmod(coord, 360.0);
      if (olng < -180.0) {
        olng += 360.0;
      } else if (180.0 < olng) {
        olng -= 360.0;
      }

      double t = (olng + latitude)*D2R;
      double x = cosdec*sin(t);
      double y = 0.0;
      double z = sindec*cos(t);
      double r = sqrt(x*x + y*y);
      if (x == 0.0 || r < fabs(z)) {
        // No solution.
        return 1;
      }

      double u = atan2(y, x);
      double v = acos(z/r);

      ha = (u + v)*R2D;
      if (ha < -180.0) {
        ha += 360.0;
      } else if (180.0 < ha) {
        ha -= 360.0;
      }

      ha = fabs(ha);
      if (mode[5] == 'r') {
        ha = -ha;
      }

    } else if (strcmp(mode, "olat") == 0) {
      // Sun at the specified apparent occidental latitude.
      double olat = coord;

      double x = 0.0;
      double y = -cosdec;
      double z = -sin(olat*D2R);
      double r = sqrt(x*x + y*y);
      if (y == 0.0 || r < fabs(z)) {
        // No solution.
        return 1;
      }

      double u = atan2(y, x);
      double v = acos(z/r);

      // Select the appropriate root.
      for (int j = -1; j <= 1; j += 2) {
        ha = (u + j*v)*R2D;
        if (ha < -180.0) {
          ha += 360.0;
        } else if (180.0 < ha) {
          ha -= 360.0;
        }
        if (-90.0 <= ha && ha < 90.0) break;
      }

    } else {
      // Unrecognised mode.
      return 1;
    }

    // Normalise the hour angle.
    if (ha < -180.0) {
      ha += 360.0;
    } else if (180.0 < ha) {
      ha -= 360.0;
    }

    // Local apparent sidereal time of specified coordinate.
    double last0 = fmod((alpha+ha)/15.0, 24.0);

    // Greenwich mean sidereal time corresponding to UTC (hr).
    double gmst = fmod(6.697374558 + 0.06570982441908*D0 + 1.00273790935*utc,
                       24.0);

    // Longitude of the ascending node of the Moon (deg).
    double omega = 125.04 - 0.052954*D;

    // Approximate nutation in longitude (hr).
    double dpsi = -0.000319*sin(omega*D2R) - 0.000024*sin(2.0*L*D2R);

    // Equation of the Equinoxes (hr).
    double eqeq = dpsi*cos(epsilon);

    // Greenwich apparent sidereal time corresponding to UTC (hr).
    double gast = gmst + eqeq;

    // Local apparent sidereal time corresponding to UTC (hr).
    double last = fmod(gast + lnghr, 24.0);

    // UTC of specified coordinate.
    utc = fmod(utc + (last0 - last)*1.00273790935, 24.0);
    if (utc < 0.0) utc += 24.0;
  }


  // Copy or compute values to be returned.
  // True Solar right ascension (deg).
  if (ra_) {
    *ra_ = alpha;
  }

  // True Solar declination (deg).
  if (dec_) {
    *dec_ = delta;
  }

  // Equation of time (min).
  if (eot_) {
    *eot_ = (L - alpha) * 4.0;
    if (*eot_ < -720.0) {
      *eot_ += 1440.0;
    } else if (720.0 < *eot_) {
      *eot_ -= 1440.0;
    }
  }

  // UTC of required passage (hr).
  if (utc_) {
    *utc_ = utc;
  }

  // Compute apparent Solar coordinates.
  double cosha = cos(ha*D2R);
  double sinha = sin(ha*D2R);
  double az = 90.0 - atan2(-sinlat*cosdec*cosha + coslat*sindec,
                                  -cosdec*sinha)*R2D;

  // Normalise.
  az = fmod(az, 360.0);
  if (az < 0.0) az += 360.0;

  double el = asin(coslat*cosdec*cosha + sinlat*sindec)*R2D;

  // Correct for refraction.
  double corr;
  refract(el, &corr);
  el += corr;

  double cosaz = cos(az*D2R);
  double sinaz = sin(az*D2R);
  double cosel = cos(el*D2R);
  double sinel = sin(el*D2R);

  // Apparent hour angle.
  if (ha_) {
    *ha_ = -90.0 - atan2(sinlat*cosel*cosaz - coslat*sinel, cosel*sinaz)*R2D;
  }

  // Azimuth.
  if (az_) {
    *az_ = az;
  }

  // Apparent elevation.
  if (el_) {
    *el_ = el;
  }

  // Apparent boreal longitude.
  if (blng_) {
    *blng_ = -90.0 + atan2(sinel, -cosel*sinaz)*R2D;
  }

  // Apparent boreal latitude.
  if (blat_) {
    *blat_ = asin(cosel*cosaz)*R2D;
  }

  // Apparent occidental longitude.
  if (olng_) {
    *olng_ = 90.0 + atan2(-sinel, cosel*cosaz)*R2D;
  }

  // Apparent occidental latitude.
  if (olat_) {
    *olat_ = asin(-cosel*sinaz)*R2D;
  }


  return 0;
}


//============================================================================
// refract() - Compute a correction for atmospheric refraction
// -----------------------------------------------------------
// refract() computes an approximate correction for atmospheric refraction.
//
// Given:
//   el        double    True (geometric) Solar elevation (deg).
//
// Returned:
//   corr      double*   Correction to be added to the true Solar elevation to
//                       give the apparent elevation (deg).
//
// Function return value:
//             int       Status return value:
//                         0: Success.
//
// Notes:
//   1: Formulae from www.esrl.noaa.gov/gmd/grad/solcalc/calcdetails.html
//
//============================================================================

int refract(
  double el,
  double *corr)

{
  const double PI  = 3.141592653589793238462643;
  const double D2R = PI / 180.0;

  // Compute the correction in arcsec.
  if (el < -0.575) {
    *corr = -20.744 / tan(el*D2R);

  } else if (el < 5.0) {
    *corr = 1735.0 - (518.2 - (103.4 - (12.79 - 0.711*el)*el)*el)*el;

  } else if (el < 85.0) {
    double cotel = 1.0 / tan(el*D2R);
    double cot2el = cotel*cotel;
    *corr = (58.1 - (0.07 - 0.000086*cot2el)*cot2el)*cotel;

  } else {
    *corr = 0.0;
  }

  // Arcsec to degrees.
  *corr /= 3600.0;

  return 0;
}
