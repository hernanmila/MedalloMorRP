#include <a_samp>

#define BLANCO       0xFFFFFFFF
#define VERDE        0x33CC33FF
#define ROJO         0xE74C3CFF
#define AMARILLO     0xF1C40FFF
#define AZUL         0x3498DBFF

#define DINERO_INICIAL 2500
#define PAGO_TRABAJO 350

enum
{
    FAC_CIVIL = 0,
    FAC_POLICIA,
    FAC_MEDICOS,
    FAC_MECANICOS,
    FAC_TAXISTAS,
    FAC_GOBIERNO,
    FAC_BANDAS
};

new Faccion[MAX_PLAYERS];
new Rango[MAX_PLAYERS];
new Herido[MAX_PLAYERS];

stock EnviarError(playerid)
{
    SendClientMessage(playerid, ROJO,
        "No perteneces a esta faccion o no tienes permiso.");
    return 1;
}

stock ObtenerNombreFaccion(faccion, destino[], tamano)
{
    switch (faccion)
    {
        case FAC_POLICIA: format(destino, tamano, "Policia");
        case FAC_MEDICOS: format(destino, tamano, "Medicos");
        case FAC_MECANICOS: format(destino, tamano, "Mecanicos");
        case FAC_TAXISTAS: format(destino, tamano, "Taxistas");
        case FAC_GOBIERNO: format(destino, tamano, "Gobierno");
        case FAC_BANDAS: format(destino, tamano, "Bandas");
        default: format(destino, tamano, "Civil");
    }
    return 1;
}

stock EnviarRadio(faccion, mensaje[])
{
    for (new i = 0; i < MAX_PLAYERS; i++)
    {
        if (IsPlayerConnected(i) && Faccion[i] == faccion)
        {
            SendClientMessage(i, AZUL, mensaje);
        }
    }
    return 1;
}

stock BuscarJugador(id)
{
    if (id < 0 || id >= MAX_PLAYERS) return INVALID_PLAYER_ID;
    if (!IsPlayerConnected(id)) return INVALID_PLAYER_ID;
    return id;
}

public OnGameModeInit()
{
    SetGameModeText("Medallo Mor RP");
    ShowPlayerMarkers(PLAYER_MARKERS_MODE_GLOBAL);
    ShowNameTags(1);
    SetWorldTime(18);
    SetWeather(10);

    AddPlayerClass(0, 1481.0, -1771.0, 18.8, 0.0,
        0, 0, 0, 0, 0, 0);

    print("Medallo Mor RP: nueva GM iniciada.");
    return 1;
}

public OnPlayerConnect(playerid)
{
    Faccion[playerid] = FAC_CIVIL;
    Rango[playerid] = 0;
    Herido[playerid] = 0;

    ResetPlayerMoney(playerid);
    GivePlayerMoney(playerid, DINERO_INICIAL);

    SendClientMessage(playerid, VERDE,
        "Bienvenido a Medallo Mor RP.");
    SendClientMessage(playerid, BLANCO,
        "Escribe /ayuda para conocer los comandos.");
    return 1;
}

public OnPlayerSpawn(playerid)
{
    if (Herido[playerid])
    {
        SetPlayerHealth(playerid, 35.0);
        SendClientMessage(playerid, AMARILLO,
            "Estas herido. Necesitas atencion medica.");
    }
    return 1;
}

public OnPlayerDeath(playerid, killerid, reason)
{
    Herido[playerid] = 1;
    return 1;
}

public OnPlayerCommandText(playerid, cmdtext[])
{
    new id, dinero, mensaje[144], nombre[MAX_PLAYER_NAME];
    new faccionNombre[24];

    if (!strcmp(cmdtext, "/ayuda", true))
    {
        SendClientMessage(playerid, AMARILLO,
            "===== COMANDOS GENERALES =====");
        SendClientMessage(playerid, BLANCO,
            "/estadisticas /trabajar /faccion /tienda");
        SendClientMessage(playerid, BLANCO,
            "/curarse /ayudafaccion");
        SendClientMessage(playerid, BLANCO,
            "La radio y los comandos de faccion son privados.");
        return 1;
    }

    if (!strcmp(cmdtext, "/estadisticas", true))
    {
        ObtenerNombreFaccion(Faccion[playerid],
            faccionNombre, sizeof(faccionNombre));

        GetPlayerName(playerid, nombre, sizeof(nombre));
        format(mensaje, sizeof(mensaje),
            "Jugador: %s | Dinero: $%d | Faccion: %s | Rango: %d",
            nombre, GetPlayerMoney(playerid),
            faccionNombre, Rango[playerid]);

        SendClientMessage(playerid, BLANCO, mensaje);
        return 1;
    }

    if (!strcmp(cmdtext, "/trabajar", true))
    {
        GivePlayerMoney(playerid, PAGO_TRABAJO);
        SendClientMessage(playerid, VERDE,
            "Terminaste tu trabajo y ganaste $350.");
        return 1;
    }

    if (!strcmp(cmdtext, "/faccion", true))
    {
        ObtenerNombreFaccion(Faccion[playerid],
            faccionNombre, sizeof(faccionNombre));

        format(mensaje, sizeof(mensaje),
            "Tu faccion es %s. Tu rango es %d.",
            faccionNombre, Rango[playerid]);

        SendClientMessage(playerid, AZUL, mensaje);
        return 1;
    }

    if (!strcmp(cmdtext, "/tienda", true))
    {
        SendClientMessage(playerid, AMARILLO,
            "===== TIENDA =====");
        SendClientMessage(playerid, BLANCO,
            "/comprarbotiquin - $500");
        SendClientMessage(playerid, BLANCO,
            "/comprarchaleco - $1000");
        return 1;
    }

    if (!strcmp(cmdtext, "/comprarbotiquin", true))
    {
        if (GetPlayerMoney(playerid) < 500)
            return SendClientMessage(playerid, ROJO,
                "No tienes suficiente dinero.");

        GivePlayerMoney(playerid, -500);
        SetPlayerHealth(playerid, 100.0);
        Herido[playerid] = 0;

        SendClientMessage(playerid, VERDE,
            "Compraste y usaste un botiquin.");
        return 1;
    }

    if (!strcmp(cmdtext, "/comprarchaleco", true))
    {
        if (GetPlayerMoney(playerid) < 1000)
            return SendClientMessage(playerid, ROJO,
                "No tienes suficiente dinero.");

        GivePlayerMoney(playerid, -1000);
        SetPlayerArmour(playerid, 50.0);
        SendClientMessage(playerid, VERDE,
            "Compraste un chaleco.");
        return 1;
    }

    if (!strcmp(cmdtext, "/curarse", true))
    {
        if (GetPlayerMoney(playerid) < 300)
            return SendClientMessage(playerid, ROJO,
                "Necesitas $300 para curarte.");

        GivePlayerMoney(playerid, -300);
        SetPlayerHealth(playerid, 100.0);
        Herido[playerid] = 0;

        SendClientMessage(playerid, VERDE,
            "Recibiste atencion medica.");
        return 1;
    }

    // RADIO PRIVADA DE CADA FACCIÓN
    if (!strncmp(cmdtext, "/radiof ", 8, true))
    {
        if (Faccion[playerid] == FAC_CIVIL)
            return EnviarError(playerid);

        GetPlayerName(playerid, nombre, sizeof(nombre));
        ObtenerNombreFaccion(Faccion[playerid],
            faccionNombre, sizeof(faccionNombre));

        format(mensaje, sizeof(mensaje),
            "[RADIO %s] %s: %s",
            faccionNombre, nombre, cmdtext[8]);

        EnviarRadio(Faccion[playerid], mensaje);
        return 1;
    }

    // AYUDA PRIVADA DE LA FACCIÓN
    if (!strcmp(cmdtext, "/ayudafaccion", true))
    {
        if (Faccion[playerid] == FAC_CIVIL)
            return EnviarError(playerid);

        SendClientMessage(playerid, AMARILLO,
            "===== COMANDOS DE TU FACCION =====");
        SendClientMessage(playerid, BLANCO,
            "/radiof [mensaje]");

        switch (Faccion[playerid])
        {
            case FAC_POLICIA:
            {
                SendClientMessage(playerid, BLANCO,
                    "/placa /detener [id] /multar [id]");
            }
            case FAC_MEDICOS:
            {
                SendClientMessage(playerid, BLANCO,
                    "/revivir [id]");
            }
            case FAC_MECANICOS:
            {
                SendClientMessage(playerid, BLANCO,
                    "/reparar");
            }
            case FAC_TAXISTAS:
            {
                SendClientMessage(playerid, BLANCO,
                    "/taxi");
            }
            case FAC_GOBIERNO:
            {
                SendClientMessage(playerid, BLANCO,
                    "/anuncio [mensaje]");
            }
            case FAC_BANDAS:
            {
                SendClientMessage(playerid, BLANCO,
                    "Comandos de banda: proximamente.");
            }
        }
        return 1;
    }

    // COMANDOS EXCLUSIVOS DE POLICÍA
    if (!strcmp(cmdtext, "/placa", true))
    {
        if (Faccion[playerid] != FAC_POLICIA)
            return EnviarError(playerid);

        SendClientMessage(playerid, AZUL,
            "Identificacion policial activada.");
        return 1;
    }

    if (!strncmp(cmdtext, "/detener ", 9, true))
    {
        if (Faccion[playerid] != FAC_POLICIA)
            return EnviarError(playerid);

        id = BuscarJugador(strval(cmdtext[9]));
        if (id == INVALID_PLAYER_ID)
            return SendClientMessage(playerid, ROJO,
                "Jugador no encontrado.");

        SendClientMessage(id, ROJO,
            "Un oficial te ha detenido. Continua el rol.");
        SendClientMessage(playerid, VERDE,
            "Iniciaste una detencion de rol.");
        return 1;
    }

    if (!strncmp(cmdtext, "/multar ", 8, true))
    {
        if (Faccion[playerid] != FAC_POLICIA)
            return EnviarError(playerid);

        id = BuscarJugador(strval(cmdtext[8]));
        if (id == INVALID_PLAYER_ID)
            return SendClientMessage(playerid, ROJO,
                "Jugador no encontrado.");

        SendClientMessage(id, AMARILLO,
            "Un oficial te ha notificado una multa de rol.");
        SendClientMessage(playerid, VERDE,
            "Multa notificada. El cobro se agregara despues.");
        return 1;
    }

    // COMANDOS EXCLUSIVOS DE MÉDICOS
    if (!strncmp(cmdtext, "/revivir ", 9, true))
    {
        if (Faccion[playerid] != FAC_MEDICOS)
            return EnviarError(playerid);

        id = BuscarJugador(strval(cmdtext[9]));
        if (id == INVALID_PLAYER_ID)
            return SendClientMessage(playerid, ROJO,
                "Jugador no encontrado.");

        Herido[id] = 0;
        SetPlayerHealth(id, 100.0);

        SendClientMessage(id, VERDE,
            "El personal medico te atendio.");
        SendClientMessage(playerid, VERDE,
            "Paciente atendido.");
        return 1;
    }

    // COMANDO EXCLUSIVO DE MECÁNICOS
    if (!strcmp(cmdtext, "/reparar", true))
    {
        if (Faccion[playerid] != FAC_MECANICOS)
            return EnviarError(playerid);

        if (!IsPlayerInAnyVehicle(playerid))
            return SendClientMessage(playerid, ROJO,
                "Debes estar en un vehiculo.");

        RepairVehicle(GetPlayerVehicleID(playerid));
        SendClientMessage(playerid, VERDE,
            "Vehiculo reparado.");
        return 1;
    }

    // COMANDO EXCLUSIVO DE TAXISTAS
    if (!strcmp(cmdtext, "/taxi", true))
    {
        if (Faccion[playerid] != FAC_TAXISTAS)
            return EnviarError(playerid);

        SendClientMessage(playerid, VERDE,
            "Servicio de taxi activado.");
        return 1;
    }

    // COMANDO EXCLUSIVO DE GOBIERNO
    if (!strncmp(cmdtext, "/anuncio ", 9, true))
    {
        if (Faccion[playerid] != FAC_GOBIERNO)
            return EnviarError(playerid);

        format(mensaje, sizeof(mensaje),
            "[GOBIERNO] %s", cmdtext[9]);
        SendClientMessageToAll(AMARILLO, mensaje);
        return 1;
    }

    if (cmdtext[0] == '/')
    {
        SendClientMessage(playerid, ROJO,
            "Comando desconocido. Usa /ayuda.");
        return 1;
    }

    return 0;
}
