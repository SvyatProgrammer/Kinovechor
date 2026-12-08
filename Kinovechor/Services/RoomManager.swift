//
//  RoomManager.swift
//  Kinovechor
//
//  Created by Свят on 20.10.26.
//

import Foundation
import Combine
import FirebaseAuth
import FirebaseDatabase

class RoomManager : ObservableObject {
    @Published var isInRoom : Bool = false
    @Published var currentRoomId : String? = nil
    @Published var errorMessage : String? = nil
    @Published var isLoading : Bool = true
    @Published var currentCreatorId : String? = nil
    @Published var isChangingRoomPassword : Bool = false
    @Published var roomMembers : [String] = []
    @Published var roomLibraryItems : [LibraryItem] = []
    @Published var isSaveLibraryItem : Bool = false
    @Published var isUpdateLibraryItem : Bool = false
    @Published var isFetchRoomLibrary : Bool = false
    @Published var selectedLibraryItem : LibraryItem? = nil
    @Published var isFetchSelectedLibraryItem : Bool = false
    
    private var ref = Database.database().reference()
    
    init() {
        checkActiveRoom()
    }
    
    // MARK: Check active room
    func checkActiveRoom(completion: (() -> Void)? = nil) {
        guard let currentUserId = Auth.auth().currentUser?.uid else {
            DispatchQueue.main.async {
                self.isLoading = false
                completion?()
            }
            return
        }
        
        DispatchQueue.main.async {
            self.isLoading = true
        }
        
        ref.child("rooms").getData() { [weak self] error, snapshot in
            guard let self = self else { return }
            
            DispatchQueue.main.async {
                defer {
                    self.isLoading = false
                    completion?()
                }
                
                guard let roomsDict = snapshot?.value as? [String: [String: Any]] else { return }
                
                for (roomId, roomData) in roomsDict {
                    if let members = roomData["members"] as? [String: Bool], members[currentUserId] == true {
                        DispatchQueue.main.async {
                            self.currentRoomId = roomId
                            self.currentCreatorId = roomData["creatorId"] as? String
                            self.isInRoom = true
                        }
                    }
                }
            }
        }
    }
    
    // MARK: Create room with password
    func createRoom(password : String, completion : @escaping (Bool) -> Void) {
        guard let currentUserId = Auth.auth().currentUser?.uid else {
            self.errorMessage = "Пользователь не автаризован"
            completion(false)
            return
        }
        
        let roomId = String(Int.random(in: 100000...999999))
        
        let roomData : [String : Any] = [
            "creatorId" : currentUserId,
            "password" : password,
            "createdAt" : Date().timeIntervalSince1970,
            "members" : [currentUserId : true]
        ]
        
        ref.child("rooms").child(roomId).setValue(roomData) { [weak self] error, _ in
            DispatchQueue.main.async {
                if let error = error {
                    self?.errorMessage = error.localizedDescription
                    completion(false)
                    return
                }
                
                self?.currentRoomId = roomId
                self?.currentCreatorId = currentUserId
                self?.isInRoom = true
                self?.errorMessage = nil
                completion(true)
            }
        }
    }
    
    // MARK: Join room by ID and password
    func joinRoom(roomId : String, password : String, completion : @escaping (Bool) -> Void) {
        guard let currentUserId = Auth.auth().currentUser?.uid else {
            self.errorMessage = "Пользователь не автаризован"
            completion(false)
            return
        }
        
        let cleanRoomId = roomId.trimmingCharacters(in: .whitespacesAndNewlines)
        
        ref.child("rooms").child(cleanRoomId).getData { [weak self] error, snapshot in
            DispatchQueue.main.async {
                if let error = error {
                    self?.errorMessage = error.localizedDescription
                    completion(false)
                    return
                }
                
                guard snapshot?.exists() == true, let roomDict = snapshot?.value as? [String : Any], let dbPassword = roomDict["password"] as? String else {
                    self?.errorMessage = "Комната с таким ID не найдена"
                    completion(false)
                    return
                }
                
                if dbPassword == password {
                    self?.ref.child("rooms").child(cleanRoomId).child("members").child(currentUserId).setValue(true)
                    self?.currentRoomId = cleanRoomId
                    self?.currentCreatorId = roomDict["creatorId"] as? String
                    self?.isInRoom = true
                    self?.errorMessage = nil
                    completion(true)
                } else {
                    self?.errorMessage = "Неверный пароль от комнаты"
                    completion(false)
                }
            }
        }
    }
    
    // MARK: Leaving from room
    func leaveRoom() {
        guard let currentUserId = Auth.auth().currentUser?.uid, let roomId = currentRoomId else {
            resetLocalState()
            return
        }
        
        let roomRef = ref.child("rooms").child(roomId)
        
        roomRef.getData { [weak self] _, snapshot in
            guard let self = self, let roomDict = snapshot?.value as? [String: Any] else {
                DispatchQueue.main.async { self?.resetLocalState() }
                return
            }
            
            let creatorId = roomDict["creatorId"] as? String
            var members = roomDict["members"] as? [String: Bool] ?? [:]
            
            members.removeValue(forKey: currentUserId)
            
            DispatchQueue.main.async {
                if members.isEmpty {
                    roomRef.removeValue()
                    self.resetLocalState()
                } else {
                    if creatorId == currentUserId, let newCreatorId = members.keys.first {
                        roomRef.updateChildValues([
                            "creatorId": newCreatorId,
                            "members": members
                        ]) { _, _ in
                            self.resetLocalState()
                        }
                    } else {
                        roomRef.child("members").child(currentUserId).removeValue { _, _ in
                            self.resetLocalState()
                        }
                    }
                }
            }
        }
    }
    
    func resetLocalState() {
        self.currentRoomId = nil
        self.isInRoom = false
        self.currentCreatorId = nil
        self.roomMembers = []
    }
    
    // MARK: Change room password if you're a creator
    func updateRoomPassword(newPassword : String, completion : @escaping (Bool) -> Void) {
        guard let roomId = currentRoomId, let currentUserId = Auth.auth().currentUser?.uid else {
            completion(false)
            return
        }
        
        isChangingRoomPassword = true
        
        let roomRef = ref.child("rooms").child(roomId)
        
        roomRef.child("creatorId").getData() { [weak self] _, snapshot in
            guard let creatorId = snapshot?.value as? String, creatorId == currentUserId else {
                DispatchQueue.main.async {
                    self?.isChangingRoomPassword = false
                    self?.errorMessage = "Только владелец комнаты может менять пароль"
                    completion(false)
                }
                return
            }
            
            roomRef.updateChildValues(["password": newPassword]) { error, _ in
                DispatchQueue.main.async {
                    self?.isChangingRoomPassword = false
                    if let error = error {
                        self?.errorMessage = error.localizedDescription
                        completion(false)
                    } else {
                        completion(true)
                    }
                }
            }
        }
    }
    
    // MARK: Get member in room
    func fetchRoomMembers() {
        guard let roomId = currentRoomId, let currentUserId = Auth.auth().currentUser?.uid else {
            roomMembers = []
            return;
        }
        
        ref.child("rooms").child(roomId).child("members").observe(.value) { [weak self] snapshot in
            guard let self = self else { return }
            
            if let membersDict = snapshot.value as? [String: Bool] {
                DispatchQueue.main.async {
                    self.roomMembers = Array(membersDict.keys)
                    
                    if self.isInRoom, !membersDict.keys.contains(currentUserId) {
                        self.resetLocalState()
                        self.errorMessage = "Вас исключили из комнаты"
                    }
                }
            } else {
                DispatchQueue.main.async {
                    self.roomMembers = []
                }
            }
        }
    }
    
    // MARK: Kick member from room
    func kickMember(targetUid : String, completion : @escaping (Bool) -> Void) {
        guard let roomId = currentRoomId, let currentUserId = Auth.auth().currentUser?.uid else {
            completion(false)
            return
        }
        
        guard targetUid != currentUserId else {
            completion(false)
            return
        }
        
        let roomRef = ref.child("rooms").child(roomId)
        
        roomRef.child("creatorId").getData() { [weak self] _, snapshot in
            guard let creatorId = snapshot?.value as? String, creatorId == currentUserId else {
                DispatchQueue.main.async {
                    self?.errorMessage = "Только владелец комнаты может выгонять участника"
                    completion(false)
                }
                return
            }
            
            roomRef.child("members").child(targetUid).removeValue { error, _ in
                DispatchQueue.main.async {
                    if let error = error {
                        self?.errorMessage = error.localizedDescription
                        completion(false)
                    } else {
                        completion(true)
                    }
                }
            }
        }
    }
    
    // MARK: Add to library
    func saveItemToLibrary(item : LibraryItem, completion : @escaping(Bool) -> Void) {
        guard let roomId = currentRoomId else {
            completion(false)
            return
        }
        
        isSaveLibraryItem = true
        
        let itemRef = ref.child("rooms").child(roomId).child("library").child(String(item.id))
        let itemDict = item.toDictionary()
        
        itemRef.setValue(itemDict) { error, _ in
            DispatchQueue.main.async {
                self.isSaveLibraryItem = false
                completion(error == nil)
            }
        }
    }
    
    // MARK: Remove movie from library
    func removeItemFromLibrary(itemId : Int, completion : @escaping (Bool) -> Void) {
        guard let roomId = currentRoomId else {
            completion(false)
            return
        }
        
        ref.child("rooms").child(roomId).child("library").child(String(itemId)).removeValue { error, _ in
            DispatchQueue.main.async {
                completion(error == nil)
            }
        }
    }
    
    // MARK: Update library item
    func updateLibraryItem(item : LibraryItem, completion : @escaping (Bool) -> Void) {
        guard let roomId = currentRoomId else {
            completion(false)
            return
        }
        
        isUpdateLibraryItem = true
        
        let itemRef = ref.child("rooms").child(roomId).child("library").child(String(item.id))
        let itemDict = item.toDictionary()
        
        itemRef.setValue(itemDict) { error, _ in
            DispatchQueue.main.async {
                self.isUpdateLibraryItem = false
                completion(error == nil)
            }
        }
    }
    
    // MARK: Listener movie library
    func fetchRoomLibrary() {
        guard let roomId = currentRoomId else {
            roomLibraryItems = []
            return
        }
        
        isFetchRoomLibrary = true
        
        ref.child("rooms").child(roomId).child("library").observe(.value) { [weak self] snapshot in
            guard let self = self else { return }
            
            var loadedItems : [LibraryItem] = []
            
            for child in snapshot.children {
                if let snap = child as? DataSnapshot,
                   let dict = snap.value as? [String: Any],
                   let data = try? JSONSerialization.data(withJSONObject: dict),
                   let movie = try? JSONDecoder().decode(LibraryItem.self, from: data) {
                    loadedItems.append(movie)
                }
            }
            
            DispatchQueue.main.async {
                self.isFetchRoomLibrary = false
                self.roomLibraryItems = loadedItems
            }
        }
    }
    
    // MARK: Save selected LibraryItem
    func saveSelectedLibraryItem(item : LibraryItem, completion : @escaping(Bool) -> Void) {
        guard let roomId = currentRoomId else {
            completion(false)
            return
        }
        
        let itemRef = ref.child("rooms").child(roomId).child("selectedItem")
        
        itemRef.setValue(item.id) { error, _ in
            DispatchQueue.main.async {
                completion(error == nil)
            }
        }
    }
    
    // MARK: Fetch selected LibraryItem
    func fetchSelectedLibraryItem() {
        guard let roomId = currentRoomId else {
            selectedLibraryItem = nil
            return
        }
        
        isFetchSelectedLibraryItem = true
        
        let itemRef = ref.child("rooms").child(roomId).child("selectedItem")
        
        itemRef.observe(.value) { [weak self] snapshot in
            guard let self else { return }
            let selectedId = snapshot.value as? Int
            
            DispatchQueue.main.async {
                self.isFetchSelectedLibraryItem = false
                self.selectedLibraryItem = selectedId.flatMap { id in
                    self.roomLibraryItems.first { $0.id == id }
                }
            }
        }
    }
    
    // MARK: Remove selected LibraryItem
    func removeSelectedLibraryItem(completion : @escaping (Bool) -> Void) {
        guard let roomId = currentRoomId else {
            completion(false)
            return
        }
        
        ref.child("rooms").child(roomId).child("selectedItem").removeValue { error, _ in
            DispatchQueue.main.async {
                self.selectedLibraryItem = nil
                completion(error == nil)
            }
        }
    }
}
