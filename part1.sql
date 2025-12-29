
CREATE TABLE Musician (
    MusicianID  INT AUTO_INCREMENT  PRIMARY KEY,
    Name VARCHAR(100),
    Street VARCHAR(100),
    City VARCHAR(100)
);

CREATE TABLE MusicianPhone (
    Phone VARCHAR(20) NOT NULL,
    MusicianID INT NOT NULL,

    PRIMARY KEY (MusicianID, Phone),
    FOREIGN KEY (MusicianID) REFERENCES  Musician(MusicianID) ON DELETE CASCADE
);

CREATE TABLE Instrument (
    InstrumentName VARCHAR(150) PRIMARY KEY ,
    MusicianKey VARCHAR(100) NOT NULL
);

CREATE TABLE Album (
    AlbumID INT AUTO_INCREMENT  PRIMARY KEY,
    Title VARCHAR(100) UNIQUE,
    CopyrightDate Date ,
    ProducerID INT ,

    FOREIGN KEY (ProducerID) REFERENCES Musician(MusicianID) ON DELETE SET NULL
);

CREATE TABLE Song (
    SongTitle VARCHAR(100) PRIMARY KEY ,
    Author VARCHAR(100),
    AlbumID INT NOT NULL ,

    FOREIGN KEY (AlbumID) REFERENCES Album(AlbumID)
);

-- MANY TO MANY   MAKE HIM IN NEW TABLE

CREATE TABLE Musician_Instrument(
    InstrumentName VARCHAR(150) NOT NULL ,
    MusicianID INT NOT NULL,

    PRIMARY KEY (MusicianID , InstrumentName),
    FOREIGN KEY (MusicianID) REFERENCES Musician(MusicianID) ON DELETE CASCADE,
    FOREIGN KEY (InstrumentName) REFERENCES Instrument(InstrumentName) ON DELETE CASCADE
);

CREATE TABLE Musician_Song (
    MusicianID INT NOT NULL,
    SongTitle VARCHAR(100) NOT NULL,

    PRIMARY KEY (MusicianID , SongTitle),
    FOREIGN KEY (MusicianID) REFERENCES Musician(MusicianID) ON DELETE CASCADE,
    FOREIGN KEY (SongTitle) REFERENCES Song(SongTitle) ON DELETE CASCADE
);

